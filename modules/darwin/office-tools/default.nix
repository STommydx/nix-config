{ pkgs, ... }:

{
  # Office software
  environment.systemPackages = with pkgs; [
    qpdf # command line pdf manipulation tool
  ];

  homebrew = {
    casks = [
      "signal"
      "telegram"
    ];
    masApps = {
      "WhatsApp Messenger" = 310633997;
    };
  };

}
