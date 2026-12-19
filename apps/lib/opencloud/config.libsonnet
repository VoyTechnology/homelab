{
  _config+:: {
    namespace: 'opencloud',
    // Set per environment: `internal_host` (the internal gateway, LAN only), `external_host`
    // (the Cloudflare tunnel) and `oidc_host` (Pocket ID).
    // The external route stays unrendered until this is true.
    expose_externally: false,
    // The host OpenCloud and the Pocket ID client advertise: the external one once it is
    // enabled.
    host: if self.expose_externally then self.external_host else self.internal_host,
    pocketid_namespace: 'pocketid',
  },
}
