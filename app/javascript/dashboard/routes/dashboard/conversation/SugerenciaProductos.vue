<script setup>
// "Sugerencia" (BuyPal, 12/12/2026): debajo de Prioridad, lo que el cliente pidió en este chat y no teníamos
// (agotado, no lo vendemos u otra variante). Lo registra solo el ERP cada 30 min leyendo los chats
// (erp.buypal.com.pe/api/productosSolicitadosDB). Es solo para tenerlo en cuenta: sin precios.
// El ERP comprueba el token del agente con /api/v1/profile antes de responder.
import { ref, watch } from 'vue';
import { useMapGetter } from 'dashboard/composables/store';
import Button from 'dashboard/components-next/button/Button.vue';

const props = defineProps({
  conversationId: { type: [Number, String], required: true },
});

const ES_PRUEBAS = /pruebas/.test(window.location.host);
const ERP = 'https://erp.buypal.com.pe/api/productosSolicitadosDB';
const MOTIVOS = {
  agotado: { texto: 'Agotado', clase: 'bg-n-ruby-3 text-n-ruby-11' },
  no_vendemos: { texto: 'No lo vendemos', clase: 'bg-n-iris-3 text-n-iris-11' },
  variante: { texto: 'Otra variante', clase: 'bg-n-amber-3 text-n-amber-11' },
};

const currentUser = useMapGetter('getCurrentUser');
const abierto = ref(false);
const cargando = ref(false);
const error = ref('');
const registros = ref([]);
const cargadoDe = ref(null);

async function cargar() {
  cargando.value = true;
  error.value = '';
  try {
    // text/plain: petición simple (sin preflight); el token va en el cuerpo, no en la URL.
    const r = await fetch(ERP, {
      method: 'POST',
      headers: { 'Content-Type': 'text/plain' },
      body: JSON.stringify({
        accion: 'sugerencia',
        conv: String(props.conversationId),
        fuente: ES_PRUEBAS ? 'pruebas' : 'produccion',
        token: currentUser.value?.access_token,
      }),
    });
    const d = await r.json();
    if (!d.ok) throw new Error(d.error || 'No se pudo cargar');
    registros.value = d.registros || [];
    cargadoDe.value = props.conversationId;
  } catch (e) {
    error.value = 'No se pudo conectar con el ERP.';
  } finally {
    cargando.value = false;
  }
}

function alternar() {
  abierto.value = !abierto.value;
  if (abierto.value && cargadoDe.value !== props.conversationId) cargar();
}

watch(
  () => props.conversationId,
  () => {
    registros.value = [];
    cargadoDe.value = null;
    if (abierto.value) cargar();
  }
);
</script>

<template>
  <div class="relative w-full mb-2">
    <Button
      slate
      outline
      trailing-icon
      :icon="abierto ? 'i-lucide-chevron-up' : 'i-lucide-chevron-down'"
      class="w-full !px-2"
      @click="alternar"
    >
      <div class="flex items-center justify-between w-full min-w-0">
        <span class="text-sm text-n-slate-12">
          {{ 'Pidió y no tenemos' }}
        </span>
        <span
          v-if="cargadoDe === conversationId && registros.length"
          class="text-xs rounded-full px-2 bg-n-alpha-2 text-n-slate-11"
        >
          {{ registros.length }}
        </span>
      </div>
    </Button>
    <div
      v-if="abierto"
      class="mt-1 rounded-lg outline outline-1 -outline-offset-1 outline-n-weak p-2 flex flex-col gap-2"
    >
      <span v-if="cargando" class="text-xs text-n-slate-11">
        {{ 'Cargando…' }}
      </span>
      <span v-else-if="error" class="text-xs text-n-ruby-11">{{ error }}</span>
      <span v-else-if="!registros.length" class="text-xs text-n-slate-11">
        {{ 'Nada registrado en este chat.' }}
      </span>
      <template v-else>
      <div
        v-for="r in registros"
        :key="r.id"
        class="flex flex-col gap-0.5"
      >
        <div class="flex items-start justify-between gap-2">
          <span class="text-sm text-n-slate-12">
            {{ r.producto }}{{ r.cantidad > 1 ? ` × ${r.cantidad}` : '' }}
          </span>
          <span
            class="text-xs rounded-full px-2 py-0.5 whitespace-nowrap"
            :class="MOTIVOS[r.motivo]?.clase"
          >
            {{ MOTIVOS[r.motivo]?.texto || r.motivo }}
          </span>
        </div>
        <span v-if="r.nota" class="text-xs text-n-slate-11">{{ r.nota }}</span>
        <span v-if="r.evidencia" class="text-xs italic text-n-slate-10">
          “{{ r.evidencia }}”
        </span>
      </div>
      </template>
    </div>
  </div>
</template>
