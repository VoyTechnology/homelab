// Per-PVC volume usage. An OpenTelemetry Collector on every node reads the kubelet stats API and
// ships the numbers as kubelet_volume_stats_*, which k3s's kubelet does not expose itself.
// See otelcol-volumes.yaml.
local k = import 'k.libsonnet';

local container = k.core.v1.container;
local containerPort = k.core.v1.containerPort;
local volume = k.core.v1.volume;
local volumeMount = k.core.v1.volumeMount;
local configMap = k.core.v1.configMap;
local serviceAccount = k.core.v1.serviceAccount;
local clusterRole = k.rbac.v1.clusterRole;
local clusterRoleBinding = k.rbac.v1.clusterRoleBinding;
local subject = k.rbac.v1.subject;
local daemonSet = k.apps.v1.daemonSet;

local config = importstr 'otelcol-volumes.yaml';

{
  local this = self,

  volume_stats_service_account: serviceAccount.new('volume-stats'),

  // The kubelet authorizes /stats/summary as nodes/stats and /pods as nodes/pods.
  volume_stats_cluster_role:
    clusterRole.new('volume-stats')
    + clusterRole.withRules([
      { apiGroups: [''], resources: ['nodes/stats', 'nodes/pods'], verbs: ['get'] },
    ]),

  volume_stats_cluster_role_binding:
    clusterRoleBinding.new('volume-stats')
    + clusterRoleBinding.bindRole(this.volume_stats_cluster_role)
    + clusterRoleBinding.withSubjects([
      subject.withKind('ServiceAccount')
      + subject.withName('volume-stats')
      + subject.withNamespace($._config.namespace),
    ]),

  volume_stats_config_map:
    configMap.new('volume-stats-config', { 'config.yaml': config }),

  volume_stats_container::
    container.new('otelcol', this._images.otelCollector)
    + container.withArgs(['--config=/etc/otelcol/config.yaml'])
    + container.withEnv([
      { name: 'CLUSTER_NAME', value: $._config.cluster },
      { name: 'K8S_NODE_IP', valueFrom: { fieldRef: { fieldPath: 'status.hostIP' } } },
      { name: 'GRAFANA_USER', valueFrom: { secretKeyRef: { name: 'grafana-cloud', key: 'user' } } },
      { name: 'PROMETHEUS_URL', valueFrom: { secretKeyRef: { name: 'grafana-cloud', key: 'metrics-url' } } },
      { name: 'TOKEN', valueFrom: { secretKeyRef: { name: 'grafana-cloud', key: 'token' } } },
    ])
    + container.securityContext.withAllowPrivilegeEscalation(false)
    + container.securityContext.capabilities.withDrop(['ALL'])
    + container.withVolumeMounts([
      volumeMount.new('config', '/etc/otelcol', true),
    ]),

  volume_stats_daemon_set:
    daemonSet.new('volume-stats', [this.volume_stats_container])
    + daemonSet.spec.updateStrategy.withType('RollingUpdate')
    + daemonSet.spec.updateStrategy.rollingUpdate.withMaxUnavailable(1)
    // The collector does not reload its config, so a change rolls the pods.
    + daemonSet.spec.template.metadata.withAnnotations({ 'config-hash': std.md5(config) })
    + daemonSet.spec.template.spec.withServiceAccountName('volume-stats')
    + daemonSet.spec.template.spec.withNodeSelector({ 'kubernetes.io/os': 'linux' })
    + daemonSet.spec.template.spec.withTolerations([
      { effect: 'NoSchedule', operator: 'Exists' },
    ])
    + daemonSet.spec.template.spec.withVolumes([
      volume.fromConfigMap('config', 'volume-stats-config'),
    ]),
}
