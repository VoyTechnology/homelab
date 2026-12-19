{
  _config+:: {
    namespace: 'opencloud',
    // Served on the internal gateway (LAN only).
    internal_host: 'cloud.bet1.bednarzak.com',
    // Prepared for the Cloudflare tunnel; the route stays unrendered until this is true.
    external_host: 'cloud.bednarzak.com',
    expose_externally: false,
    // The address OpenCloud and the Pocket ID client advertise: the external one once it is enabled.
    url: 'https://' + (if self.expose_externally then self.external_host else self.internal_host),
    // Pocket ID is the identity provider for login.
    oidc_host: 'login.bednarzak.com',
    oidc_client_id: 'opencloud',
    pocketid_namespace: 'pocketid',
  },
}
