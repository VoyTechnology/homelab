// Files and generated secrets live on s1-bet1, in a host directory, next to Paperless.
{
  opencloud+: {
    volumes+:: {
      [d]: { hostPath: { path: '/storage/OpenCloud/' + d, type: 'DirectoryOrCreate' } }
      for d in ['config', 'data']
    },

    deployment+: { spec+: { template+: { spec+: {
      // A hostPath exists on one node only.
      nodeSelector: { 'kubernetes.io/hostname': 's1-bet1' },
      // The image runs as uid 1000, which cannot write to a directory the kubelet created as root.
      securityContext: { runAsUser: 0 },
    } } } },
  },
}
