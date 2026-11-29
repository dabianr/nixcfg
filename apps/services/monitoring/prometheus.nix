{
  config,
  lib,
  ...
}: let
  cfg = config.apps.services.monitoring.prometheus;
in {
  options.apps.services.monitoring.prometheus = {
    enable = lib.mkEnableOption "kube-prometheus-stack inside k3s";

    namespace = lib.mkOption {
      type = lib.types.str;
      default = "monitoring";
      description = "Kubernetes namespace for the Prometheus stack.";
    };
  };

  config = lib.mkIf (cfg.enable && config.apps.services.monitoring.k3s.enable) {
    services.k3s.autoDeployCharts.kube-prometheus-stack = {
      name = "kube-prometheus-stack";
      repo = "https://prometheus-community.github.io/helm-charts";
      version = "93.6.1";
      hash = "sha256-biqBiCtIg4WEcJUrCgI2aqyQbcJTvxBXNg+CUmWX/eQ=";
      targetNamespace = cfg.namespace;
      createNamespace = true;
      values = {
        prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues = false;

        # k3s 把这仨编译在进程里, 没有独立 metrics 端点; 不关就永久误报
        # KubeControllerManagerDown / KubeSchedulerDown / KubeProxyDown
        kubeControllerManager.enabled = false;
        kubeScheduler.enabled = false;
        kubeProxy.enabled = false;

        grafana.service = {
          type = "NodePort";
          nodePort = 30300;
        };
        prometheus.service = {
          type = "NodePort";
          nodePort = 30900;
        };
        alertmanager.service = {
          type = "NodePort";
          nodePort = 30903;
        };
      };
    };
  };
}
