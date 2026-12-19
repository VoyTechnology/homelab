local k = import 'github.com/jsonnet-libs/k8s-libsonnet/1.35/main.libsonnet';

// The config (the secrets generated on first start) is small and critical, so it lives on a
// Longhorn volume. The files live on s1-bet1, next to Paperless, and are mounted over NFS like
// the media apps in home-services do. The /storage/cloud directory must exist on s1-bet1 and be
// writable by uid 1000, which the image runs as.
{
  config_pvc:
    local pvc = k.core.v1.persistentVolumeClaim;
    pvc.new('opencloud-config')
    + pvc.metadata.withNamespace($._config.namespace)
    + pvc.spec.withStorageClassName('longhorn')
    + pvc.spec.withAccessModes(['ReadWriteOnce'])
    + pvc.spec.resources.withRequests({ storage: '1Gi' }),

  volumes+:: {
    config: { persistentVolumeClaim: { claimName: $.config_pvc.metadata.name } },
    data: { nfs: { server: 's1-bet1', path: '/storage/cloud' } },
  },

  // The image runs as uid 1000, and fsGroup makes the fresh Longhorn volume writable by it.
  deployment+: { spec+: { template+: { spec+: {
    securityContext: { runAsUser: 1000, runAsGroup: 1000, fsGroup: 1000 },
  } } } },
}
