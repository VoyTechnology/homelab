// Files and generated secrets live on s1-bet1, next to Paperless, and are mounted over NFS like
// the media apps in home-services do, so the pod can run on any node. The directories must exist
// on s1-bet1 and be writable by uid 1000, which the image runs as.
{
  local nfs(path) = { nfs: { server: 's1-bet1', path: '/storage/OpenCloud/' + path } },

  volumes+:: {
    config: nfs('config'),
    data: nfs('data'),
  },
}
