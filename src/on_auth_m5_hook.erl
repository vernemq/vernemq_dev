%% @hidden
-module(on_auth_m5_hook).

%% Initial MQTT 5 enhanced-authentication hook.
%%
%% This is called as an all_till_ok hook during first-round plugin selection.
%% A plugin may return next only during that selection. After a plugin returns
%% continue_authentication, subsequent rounds are routed only to that plugin
%% and returning next is invalid.
%%
%% Result fields are stage-dependent:
%%
%% * Continue Authentication may include authentication_data, reason_string,
%%   user_properties, and opaque plugin_state. It must not include principal or
%%   registration.
%% * Initial Success may include authentication_data, reason_string,
%%   user_properties, principal, and registration. It must not include
%%   plugin_state.
%%
%% principal establishes the authenticated identity. registration contains
%% connection, subscriber, session, and queue modifiers as defined by
%% enhanced_auth_m5:registration_modifiers(). If both principal.username and
%% registration.username are present, principal.username takes precedence.
%% Registration modifiers must be nested under registration; arbitrary legacy
%% auth_on_register_m5 modifiers are not accepted at the result's top level.
%% A successful initial enhanced-authentication result bypasses
%% auth_on_register_m5.
%%
%% Authentication Method is owned by VerneMQ. Plugins must not return it.
-callback on_auth_m5(Context :: enhanced_auth_m5:initial_context()) ->
    {ok, enhanced_auth_m5:initial_auth_result()} |
    {error, enhanced_auth_m5:auth_error()} |
    next.
