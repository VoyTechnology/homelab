// Per-PVC volume usage. Alloy on every node reads the kubelet stats API and ships the numbers as
// kubelet_volume_stats_*, which k3s's kubelet does not expose itself. See alloy-volumes.alloy.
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

{
  local this = self,

  alloy_volumes_service_account: serviceAccount.new('alloy-volumes'),

  // The kubelet authorizes /stats/summary as nodes/stats.
  alloy_volumes_cluster_role:
    clusterRole.new('alloy-volumes')
    + clusterRole.withRules([
      { apiGroups: [''], resources: ['nodes/stats'], verbs: ['get'] },
    ]),

  alloy_volumes_cluster_role_binding:
    clusterRoleBinding.new('alloy-volumes')
    + clusterRoleBinding.bindRole(this.alloy_volumes_cluster_role)
    + clusterRoleBinding.withSubjects([
      subject.withKind('ServiceAccount')
      + subject.withName('alloy-volumes')
      + subject.withNamespace($._config.namespace),
    ]),

  alloy_volumes_config_map:
    configMap.new('alloy-volumes-config', { 'config.alloy': importstr 'alloy-volumes.alloy' }),

  alloy_volumes_container::
    container.new('alloy', this._images.alloy)
    + container.withArgs([
      'run',
      '/etc/alloy/config.alloy',
      '--storage.path=/tmp/alloy',
      '--server.http.listen-addr=0.0.0.0:12345',
    ])
    + container.withEnv([
      { name: 'CLUSTER_NAME', value: $._config.cluster },
      { name: 'K8S_NODE_IP', valueFrom: { fieldRef: { fieldPath: 'status.hostIP' } } },
      { name: 'GRAFANA_USER', valueFrom: { secretKeyRef: { name: 'grafana-cloud', key: 'user' } } },
      { name: 'PROMETHEUS_URL', valueFrom: { secretKeyRef: { name: 'grafana-cloud', key: 'metrics-url' } } },
      { name: 'TOKEN', valueFrom: { secretKeyRef: { name: 'grafana-cloud', key: 'token' } } },
    ])
    + container.withPorts([
      containerPort.newNamed(name='http-metrics', containerPort=12345),
    ])
    + container.readinessProbe.httpGet.withPath('/-/ready')
    + container.readinessProbe.httpGet.withPort(12345)
    + container.readinessProbe.withInitialDelaySeconds(10)
    + container.withVolumeMounts([
      volumeMount.new('config', '/etc/alloy', false),
    ]),

  alloy_volumes_daemon_set:
    daemonSet.new('alloy-volumes', [
      this.alloy_volumes_container,
      // Reloads Alloy when the ConfigMap changes; it only talks to localhost:12345.
      this.alloy_config_reloader_container,
    ])
    + daemonSet.spec.updateStrategy.withType('RollingUpdate')
    + daemonSet.spec.updateStrategy.rollingUpdate.withMaxUnavailable(1)
    + daemonSet.spec.template.spec.withServiceAccountName('alloy-volumes')
    + daemonSet.spec.template.spec.withNodeSelector({ 'kubernetes.io/os': 'linux' })
    + daemonSet.spec.template.spec.withTolerations([
      { effect: 'NoSchedule', operator: 'Exists' },
    ])
    + daemonSet.spec.template.spec.withVolumes([
      volume.fromConfigMap('config', 'alloy-volumes-config'),
    ]),
}
