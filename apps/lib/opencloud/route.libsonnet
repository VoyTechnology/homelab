local utils = import 'utils/main.libsonnet';

{
  opencloud+: {
    // Served on the internal gateway (LAN only).
    route: utils.routes.httpRoute(
      'opencloud',
      $._config.internal_host,
      $.opencloud.service.metadata.name,
      $.opencloud.port,
      utils.routes.gateways.internal,
    ),

    // Exposed through the Cloudflare Gateway (a tunnel), off until `expose_externally` is set.
    external_route: if $._config.expose_externally then utils.routes.httpRoute(
      'opencloud-external',
      $._config.external_host,
      $.opencloud.service.metadata.name,
      $.opencloud.port,
      utils.routes.gateways.cloudflare,
    ) else {},
  },
}
