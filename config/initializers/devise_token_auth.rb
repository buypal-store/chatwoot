DeviseTokenAuth.setup do |config|
  # By default the authorization headers will change after each request. The
  # client is responsible for keeping track of the changing tokens. Change
  # this to false to prevent the Authorization header from changing after
  # each request.
  config.change_headers_on_each_request = false

  # By default, users will need to re-authenticate after 2 weeks. This setting
  # determines how long tokens will remain valid after they are issued.
  # Buypal (Wendy 29/12): 63 días fijos en vez de "2.months". Con una sola sesión
  # por usuario (max_number_of_devices = 1) se conserva la que vence más tarde, y
  # "2.months" es de calendario: el 29, 30 y 31 de diciembre vencen todos el 28 de
  # febrero. La sesión nueva de la mañana vencía antes que la de la tarde anterior
  # y se borraba al instante: aceptaba la clave y devolvía al login.
  # Con días fijos, una sesión nueva siempre vence después que cualquier anterior.
  # No bajar este número sin vaciar antes las sesiones guardadas (users.tokens):
  # las nuevas vencerían antes que las viejas y nadie podría entrar.
  config.token_lifespan = 63.days

  # By default, old tokens are not invalidated when password is changed.
  # Enable this option if you want to make passwords updates to logout other devices.
  config.remove_tokens_after_password_reset = true

  # Sets the max number of concurrent devices per user, which is 10 by default.
  # After this limit is reached, the oldest tokens will be removed.
  # Buypal (Wendy 14/11): una sola sesión abierta por usuario. Al entrar en otro
  # dispositivo se borra la sesión anterior y ese dispositivo vuelve al login.
  # No afecta los tokens de API (bots, n8n, scripts), que son otra tabla.
  config.max_number_of_devices = 1

  # Sometimes it's necessary to make several requests to the API at the same
  # time. In this case, each request in the batch will need to share the same
  # auth token. This setting determines how far apart the requests can be while
  # still using the same auth token.
  # config.batch_request_buffer_throttle = 5.seconds

  # This route will be the prefix for all oauth2 redirect callbacks. For
  # example, using the default '/omniauth', the github oauth2 provider will
  # redirect successful authentications to '/omniauth/github/callback'
  # config.omniauth_prefix = "/omniauth"

  # By default sending current password is not needed for the password update.
  # Uncomment to enforce current_password param to be checked before all
  # attribute updates. Set it to :password if you want it to be checked only if
  # password is updated.
  # config.check_current_password_before_update = :attributes

  # By default we will use callbacks for single omniauth.
  # It depends on fields like email, provider and uid.
  # config.default_callbacks = true

  # Makes it possible to change the headers names
  # config.headers_names = {:'access-token' => 'access-token',
  #                        :'client' => 'client',
  #                        :'expiry' => 'expiry',
  #                        :'uid' => 'uid',
  #                        :'token-type' => 'token-type' }

  # By default, only Bearer Token authentication is implemented out of the box.
  # If, however, you wish to integrate with legacy Devise authentication, you can
  # do so by enabling this flag. NOTE: This feature is highly experimental!
  # config.enable_standard_devise_support = false
end
