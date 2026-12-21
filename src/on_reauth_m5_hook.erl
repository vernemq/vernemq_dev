%% @hidden
-module(on_reauth_m5_hook).

%% MQTT 5 re-authentication hook for an established connection.
%%
%% This is called as an all_till_ok hook during first-round plugin selection.
%% After a plugin returns continue_authentication, subsequent rounds are routed
%% only to that plugin and returning next is invalid.
%%
%% Continue Authentication may include opaque plugin_state. Success must not
%% include plugin_state. principal and registration are invalid at every stage:
%% re-authentication does not alter identity, registration, session, or queue
%% settings. Authentication Method is owned by VerneMQ and must not be returned
%% by plugins.
-callback on_reauth_m5(Context :: enhanced_auth_m5:reauth_context()) ->
    {ok, enhanced_auth_m5:reauth_result()} |
    {error, enhanced_auth_m5:auth_error()} |
    next.
