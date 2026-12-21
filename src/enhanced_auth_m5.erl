%% @hidden
-module(enhanced_auth_m5).
-include("vernemq_dev_int.hrl").

%% The context is owned by VerneMQ. Plugins should ignore unknown fields and
%% use plugin_state for data which VerneMQ must preserve between rounds.
-type context() :: initial_context() | reauth_context().

-type initial_context() ::
    #{
        version := 1,
        exchange := initial_exchange(),
        client := client_context(),
        connection := connection_context(),
        mqtt := mqtt_context(),
        plugin_state => term()
    }.

-type reauth_context() ::
    #{
        version := 1,
        exchange := reauth_exchange(),
        client := client_context(),
        connection := connection_context(),
        mqtt := mqtt_context(),
        plugin_state => term()
    }.

-type initial_exchange() ::
    #{
        id := exchange_id(),
        flow := initial_authentication,
        stage := connect | continue_authentication,
        round := non_neg_integer()
    }.

-type reauth_exchange() ::
    #{
        id := exchange_id(),
        flow := reauthentication,
        stage := reauthenticate | continue_authentication,
        round := non_neg_integer()
    }.

-type exchange_id() :: binary().

-type client_context() ::
    #{
        subscriber_id := subscriber_id(),
        username := username()
    }.

%% Connection metadata is broker-owned and intentionally extensible. Its
%% contents depend on the transport and listener configuration.
-type connection_context() :: map().

-type mqtt_context() ::
    #{
        method := utf8string(),
        %% Properties from the CONNECT or AUTH packet which caused the call.
        properties := properties()
    }.

-type initial_auth_result() :: initial_success_result() | continue_result().
-type reauth_result() :: reauth_success_result() | continue_result().

-type initial_success_result() ::
    #{
        %% Success confirms that the plugin authenticated subscriber_id.
        reason_code := success,
        authentication_data => binary(),
        reason_string => utf8string(),
        user_properties => [user_property()],
        %% The identity established by the authentication method. Its username
        %% takes precedence over a username registration modifier.
        principal => principal(),
        %% Initial connection/session modifiers. These do not trigger the
        %% legacy auth_on_register_m5 hook.
        registration => registration_modifiers()
    }.

-type reauth_success_result() ::
    #{
        reason_code := success,
        authentication_data => binary(),
        reason_string => utf8string(),
        user_properties => [user_property()]
    }.

-type principal() :: #{username := utf8string()}.

-type registration_modifiers() ::
    #{
        %% CAP/netsplit behavior for this connection; these are not ACL grants.
        allow_register => boolean(),
        allow_publish => boolean(),
        allow_subscribe => boolean(),
        allow_unsubscribe => boolean(),
        %% Connection limits.
        max_message_size => non_neg_integer(),
        max_connection_lifetime => non_neg_integer(),
        %% Final registration identity. principal.username remains authoritative.
        subscriber_id => subscriber_id_modifier(),
        username => utf8string(),
        clean_start => boolean(),
        max_message_rate => non_neg_integer(),
        max_inflight_messages => non_neg_integer(),
        shared_subscription_policy => shared_sub_policy(),
        retry_interval => non_neg_integer(),
        upgrade_qos => boolean(),
        %% Queue limits and behavior.
        max_online_messages => non_neg_integer(),
        max_offline_messages => non_neg_integer(),
        queue_type => fifo | lifo,
        max_drain_time => non_neg_integer(),
        max_msgs_per_drain_step => non_neg_integer(),
        properties => registration_properties()
    }.

%% The list must contain exactly one mountpoint and one client_id entry.
-type subscriber_id_modifier() ::
    nonempty_list({mountpoint, binary()} | {client_id, binary()}).

-type registration_properties() ::
    #{
        p_session_expiry_interval => non_neg_integer()
    }.

-type continue_result() ::
    #{
        reason_code := continue_authentication,
        authentication_data => binary(),
        reason_string => utf8string(),
        user_properties => [user_property()],
        %% Opaque plugin-owned state, stored by VerneMQ and returned only to
        %% the plugin selected for this exchange.
        plugin_state => term()
    }.

-type auth_error() ::
    #{
        reason_code := auth_error_reason_code(),
        reason_string => utf8string(),
        user_properties => [user_property()]
    }.

%% MQTT error reason names. Successful and flow-control reason names are not
%% valid in an error result.
-type auth_error_reason_code() ::
    ?UNSPECIFIED_ERROR
    | ?MALFORMED_PACKET
    | ?PROTOCOL_ERROR
    | ?IMPL_SPECIFIC_ERROR
    | ?UNSUPPORTED_PROTOCOL_VERSION
    | ?CLIENT_IDENTIFIER_NOT_VALID
    | ?BAD_USERNAME_OR_PASSWORD
    | ?NOT_AUTHORIZED
    | ?SERVER_UNAVAILABLE
    | ?SERVER_BUSY
    | ?BANNED
    | ?SERVER_SHUTTING_DOWN
    | ?BAD_AUTHENTICATION_METHOD
    | ?KEEP_ALIVE_TIMEOUT
    | ?SESSION_TAKEN_OVER
    | ?TOPIC_FILTER_INVALID
    | ?TOPIC_NAME_INVALID
    | ?PACKET_ID_IN_USE
    | ?PACKET_ID_NOT_FOUND
    | ?RECEIVE_MAX_EXCEEDED
    | ?TOPIC_ALIAS_INVALID
    | ?PACKET_TOO_LARGE
    | ?MESSAGE_RATE_TOO_HIGH
    | ?QUOTA_EXCEEDED
    | ?ADMINISTRATIVE_ACTION
    | ?PAYLOAD_FORMAT_INVALID
    | ?RETAIN_NOT_SUPPORTED
    | ?QOS_NOT_SUPPORTED
    | ?USE_ANOTHER_SERVER
    | ?SERVER_MOVED
    | ?SHARED_SUBS_NOT_SUPPORTED
    | ?CONNECTION_RATE_EXCEEDED
    | ?MAX_CONNECT_TIME
    | ?SUBSCRIPTION_IDS_NOT_SUPPORTED
    | ?WILDCARD_SUBS_NOT_SUPPORTED.

-export_type([
    context/0,
    initial_context/0,
    reauth_context/0,
    initial_exchange/0,
    reauth_exchange/0,
    exchange_id/0,
    client_context/0,
    connection_context/0,
    mqtt_context/0,
    initial_auth_result/0,
    initial_success_result/0,
    reauth_result/0,
    reauth_success_result/0,
    continue_result/0,
    principal/0,
    registration_modifiers/0,
    subscriber_id_modifier/0,
    registration_properties/0,
    auth_error/0,
    auth_error_reason_code/0
]).
