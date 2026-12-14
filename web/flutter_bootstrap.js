{{flutter_js}}
{{flutter_build_config}}

const swVersion = {{flutter_service_worker_version}};
_flutter.loader.load({
  ...(swVersion ? { serviceWorkerSettings: { serviceWorkerVersion: swVersion } } : {}),
  config: {
    canvasKitForceCpuOnly: true,
  },
});
