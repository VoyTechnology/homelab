// Scaling: replica counts and CPU/memory requests and limits.
{
  opencloud_container+:: {
    // A starting point for a few users; adjust once Grafana shows real usage.
    resources: { requests: { cpu: '100m', memory: '512Mi' }, limits: { memory: '2Gi' } },
  },
}
