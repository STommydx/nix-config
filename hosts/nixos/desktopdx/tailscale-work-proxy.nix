{ config, ... }:

{
  sops.secrets.tailscale_proxy_authkey = { };

  virtualisation.oci-containers = {
    backend = "docker";
    containers.tailscale-proxy = {
      image = "tailscale/tailscale:v1.102.3";
      autoStart = true;

      environment = {
        TS_AUTHKEY = "file:/run/secrets/ts-authkey";
        TS_AUTH_ONCE = "true";
        TS_HOSTNAME = "desktopdx-proxy";
        TS_USERSPACE = "true";
        TS_SOCKS5_SERVER = ":1055";
        TS_OUTBOUND_HTTP_PROXY_LISTEN = ":1055";
        TS_ACCEPT_DNS = "true";
        TS_STATE_DIR = "/var/lib/tailscale";
        TS_ENABLE_HEALTH_CHECK = "true";
        TS_LOCAL_ADDR_PORT = "127.0.0.1:9002";
      };

      volumes = [
        "tailscale-state:/var/lib/tailscale"
        "${config.sops.secrets.tailscale_proxy_authkey.path}:/run/secrets/ts-authkey:ro"
      ];
      ports = [ "127.0.0.1:1055:1055" ];

      capabilities = {
        ALL = false;
      };
      log-driver = "json-file";
      extraOptions = [
        "--security-opt=no-new-privileges:true"
        "--health-cmd=wget -qO- http://127.0.0.1:9002/healthz"
        "--health-interval=30s"
        "--health-timeout=5s"
        "--health-retries=3"
        "--health-start-period=30s"
        "--log-opt=max-size=10m"
        "--log-opt=max-file=3"
      ];
    };
  };
}
