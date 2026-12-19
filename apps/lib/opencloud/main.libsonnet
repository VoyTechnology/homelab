// One file per responsibility, merged as mixins into the library, which is flat. The result is
// nested under `opencloud`, so the objects are `opencloud.deployment`, `opencloud.oidc_client`, ...
{
  opencloud:
    (import 'github.com/VoyTechnology/home-libsonnet/opencloud/main.libsonnet')
    + (import 'config.libsonnet')
    + (import 'images.libsonnet')
    + (import 'scaling.libsonnet')
    + (import 'namespace.libsonnet')
    + (import 'storage.libsonnet')
    + (import 'opencloud.libsonnet')
    + (import 'roles.libsonnet')
    + (import 'oidc.libsonnet')
    + (import 'route.libsonnet'),
}
