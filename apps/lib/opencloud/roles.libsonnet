local k = import 'github.com/jsonnet-libs/k8s-libsonnet/1.35/main.libsonnet';

// Roles come from the Pocket ID groups claim: infra is admin, member is a normal user and guest
// can only view (user-light). A user in none of these groups cannot sign in. The mapping can
// only be set in proxy.yaml, which is mounted next to the generated config.
{
  proxy_config:: {
    role_assignment: {
      driver: 'oidc',
      oidc_role_mapper: {
        role_claim: 'groups',
        role_mapping: [
          { role_name: 'admin', claim_value: 'infra' },
          { role_name: 'user', claim_value: 'member' },
          { role_name: 'user-light', claim_value: 'guest' },
        ],
      },
    },
  },

  proxy_configmap:
    k.core.v1.configMap.new(
      'opencloud-proxy',
      { 'proxy.yaml': std.manifestYamlDoc($.proxy_config) },
    )
    + k.core.v1.configMap.metadata.withNamespace($._config.namespace),

  env+:: {
    PROXY_ROLE_ASSIGNMENT_DRIVER: 'oidc',
    PROXY_ROLE_ASSIGNMENT_OIDC_CLAIM: 'groups',
    // The roles are only taken from the claim, nobody gets one by default.
    GRAPH_ASSIGN_DEFAULT_USER_ROLE: false,
    WEBFINGER_WEB_OIDC_CLIENT_SCOPES: 'openid profile email groups',
  },

  volumes+:: {
    proxy: { configMap: { name: $.proxy_configmap.metadata.name } },
  },

  container+:: {
    volumeMounts+: [
      { name: 'proxy', mountPath: '/etc/opencloud/proxy.yaml', subPath: 'proxy.yaml' },
    ],
  },

  // Restart the pod when the mapping changes.
  deployment+: { spec+: { template+: { metadata+: { annotations+: {
    'checksum/proxy': std.md5($.proxy_configmap.data['proxy.yaml']),
  } } } } },
}
