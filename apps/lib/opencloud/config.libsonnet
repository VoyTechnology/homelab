{
  _config+:: {
    namespace: 'opencloud',
    // Served on the internal gateway (LAN only).
    internal_host: 'cloud.bet1.bednarzak.com',
    // Prepared for the Cloudflare tunnel; the route stays unrendered until this is true.
    external_host: 'cloud.bednarzak.com',
    expose_externally: false,
    // The host OpenCloud and the Pocket ID client advertise: the external one once it is
    // enabled.
    host: if self.expose_externally then self.external_host else self.internal_host,
    // Pocket ID is the identity provider for login.
    oidc_host: 'login.bednarzak.com',
    pocketid_namespace: 'pocketid',
  },
}
