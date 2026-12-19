// The app is flat; the nesting under `opencloud` is added here.
{
  opencloud: (import 'opencloud/main.libsonnet') + {
    _config+:: {
      internal_host: 'cloud.bet1.bednarzak.com',
      external_host: 'cloud.bednarzak.com',
      // Flip to serve OpenCloud through the Cloudflare tunnel.
      expose_externally: false,
      oidc_host: 'login.bednarzak.com',
    },
  },
}
