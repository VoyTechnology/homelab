{
  _config+:: {
    namespace: 'opencloud',
    // Served on the internal gateway (LAN only).
    internalHost: 'cloud.bet1.bednarzak.com',
    // Prepared for the Cloudflare tunnel; the route stays unrendered until this is true.
    externalHost: 'cloud.bednarzak.com',
    exposeExternally: false,
    // The address OpenCloud and the Pocket ID client advertise: the external one once it is enabled.
    url: 'https://' + (if self.exposeExternally then self.externalHost else self.internalHost),
    // Files and generated secrets live on this node, in the host directory; the pod is pinned to the node.
    nodeName: 's1-bet1',
    hostPath: '/storage/OpenCloud',
    // Pocket ID is the identity provider for login.
    oidcHost: 'login.bednarzak.com',
    oidcClientId: 'opencloud',
    pocketidNamespace: 'pocketid',
  },
}
