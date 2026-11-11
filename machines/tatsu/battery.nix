{ pkgs, ... }:

let
  batteryWatch = pkgs.writeShellApplication {
    name = "battery-watch";
    runtimeInputs = with pkgs; [
      coreutils
      libnotify
      yad
      procps
      systemd
    ];
    text = ''
      bat=/sys/class/power_supply/BAT0
      warned20=0
      warned10=0

      while true; do
        cap=$(cat "$bat/capacity")
        status=$(cat "$bat/status")

        if [ "$status" = "Discharging" ]; then
          if [ "$cap" -le 3 ]; then
            systemctl hibernate || systemctl poweroff
            sleep 60
          elif [ "$cap" -le 5 ]; then
            if ! pgrep -u "$USER" -x yad >/dev/null; then
              yad --fullscreen --undecorated --on-top --sticky \
                --title "BATTERY CRITICAL" --no-buttons --center \
                --back="#b00000" --fore="#ffffff" \
                --text="<span size='60000' weight='bold'>PLUG IN THE CHARGER NOW</span>\n\n<span size='30000'>Battery: $cap% - hibernating at 3%</span>\n\n<span size='15000'>(plug in power to close this window)</span>" \
                --text-align=center --button="gtk-close:0" &
            fi
          elif [ "$cap" -le 10 ] && [ "$warned10" = 0 ]; then
            notify-send -u critical -t 0 "Battery at $cap%" "Plug in the charger!"
            warned10=1
          elif [ "$cap" -le 20 ] && [ "$warned20" = 0 ]; then
            notify-send -u critical -t 0 "Battery at $cap%" "Getting low, find a charger."
            warned20=1
          fi
        else
          warned20=0
          warned10=0
          pkill -u "$USER" -x yad || true
        fi
        sleep 30
      done
    '';
  };
in
{
  boot.resumeDevice = "/dev/disk/by-uuid/6b025d52-32f2-4169-b741-af73d7d30d5f";

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleLidSwitchDocked = "ignore";
  };
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "20min";
    HibernateOnACPower = "no";
  };

  services.upower = {
    enable = true;
    usePercentageForPolicy = true;
    percentageLow = 10;
    percentageCritical = 5;
    percentageAction = 3;
    criticalPowerAction = "Hibernate";
  };

  environment.systemPackages = [ batteryWatch ];
  systemd.user.services.battery-watch = {
    description = "Battery warnings";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${batteryWatch}/bin/battery-watch";
      Restart = "always";
      RestartSec = 5;
    };
  };
}
