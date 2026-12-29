# frozen_string_literal: true

require 'rails_helper'

# Candado del incidente del 29/12/2026 (Buypal).
# Con una sola sesión por usuario (max_number_of_devices = 1) la librería conserva la
# sesión que vence más tarde. Con un plazo de calendario ("2.months") los ingresos del
# 29, 30 y 31 de diciembre vencen todos el 28 de febrero: la sesión nueva de la mañana
# vencía antes que la de la tarde anterior y se borraba al crearse. Chatwoot aceptaba la
# clave y devolvía al login.
# Si esta prueba falla, NO promover esa rama: nadie podría ingresar en esas fechas.
RSpec.describe User do
  describe 'sesión única de Buypal' do
    let(:user) { build(:user) }

    # Crea una sesión como si el usuario ingresara en ese momento.
    def ingresar(usuario, momento, **opciones)
      travel_to(momento) { usuario.create_token(cost: 4, **opciones) }
    end

    it 'mantiene una sola sesión por usuario' do
      expect(DeviseTokenAuth.max_number_of_devices).to eq(1)
    end

    it 'usa un plazo fijo y no de calendario' do
      partes = DeviseTokenAuth.token_lifespan.parts.keys.map(&:to_sym)

      expect(partes & [:months, :years]).to be_empty
    end

    it 'deja ingresar por la mañana a quien ingresó la tarde anterior, todos los días del año' do
      tarde = Time.zone.local(2026, 12, 1, 17, 47)
      fallos = []

      400.times do
        user.tokens = {}
        ingresar(user, tarde)
        manana = tarde + 14.hours
        nueva = ingresar(user, manana)
        fallos << manana.to_date.to_s unless user.tokens.keys == [nueva.client]
        tarde += 1.day
      end

      expect(fallos).to be_empty, "La sesión nueva se borra al ingresar estos días: #{fallos.join(', ')}"
    end

    it 'reproduce el incidente con el plazo anterior de 2 meses' do
      vieja = ingresar(user, Time.zone.local(2026, 12, 28, 17, 47), lifespan: 2.months)
      ingresar(user, Time.zone.local(2026, 12, 29, 7, 30), lifespan: 2.months)

      expect(user.tokens.keys).to eq([vieja.client])
    end
  end
end
