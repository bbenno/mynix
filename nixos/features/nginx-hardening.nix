# Generic nginx L7 DoS baseline. Zones and the map are prefixed `mynix_` to
# stay clear of host-defined ones. Vhosts opt in with
#   limit_req zone=mynix_perip burst=40 nodelay;
#   limit_conn mynix_perip_conn 50;
#   if ($mynix_bad_ua) { return 444; }
{ config, lib, ... }:
{
  options.mynix.nginx.hardening.enable =
    lib.mkEnableOption "nginx rate limit zones, slowloris timeouts and a bad user-agent map";

  config = lib.mkIf config.mynix.nginx.hardening.enable {
    services.nginx.appendHttpConfig = ''
      limit_req_zone $binary_remote_addr zone=mynix_perip:10m rate=20r/s;
      limit_conn_zone $binary_remote_addr zone=mynix_perip_conn:10m;
      limit_req_status 429;
      limit_conn_status 429;

      client_header_timeout 10s;
      client_body_timeout 20s;
      send_timeout 30s;
      reset_timedout_connection on;

      map $http_user_agent $mynix_bad_ua {
        default 0;
        "" 1;
        ~*(sqlmap|nikto|masscan|zgrab|python-requests|go-http-client|libwww-perl) 1;
      }
    '';
  };
}
