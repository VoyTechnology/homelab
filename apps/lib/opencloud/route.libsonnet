local utils = import 'utils/main.libsonnet';

{
  // Served on the internal gateway (LAN only).
  route: utils.routes.httpRoute(
    'opencloud',
    $._config.internalHost,
    $.opencloudService.metadata.name,
    $.port,
    utils.routes.gateways.internal,
  ),

  // Exposed through the Cloudflare Gateway (a tunnel), off until `exposeExternally` is set.
  externalRoute: if $._config.exposeExternally then utils.routes.httpRoute(
    'opencloud-external',
    $._config.externalHost,
    $.opencloudService.metadata.name,
    $.port,
    utils.routes.gateways.cloudflare,
  ) else {},
}
