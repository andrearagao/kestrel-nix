{
  ...
}:
{
  programs.k9s = {
    enable = true;
    settings = {
      k9s = {
        liveViewAutoRefresh = false;
        refreshRate = 2;
        maxConnRetry = 5;
        ui = {
          enableMouse = true;
          headless = false;
          logoless = true;
          crumbsless = false;
          skin = "gruvbox-dark";
        };
        logger = {
          tail = 200;
          buffer = 5000;
          sinceSeconds = 300;
          textWrap = false;
          showTime = true;
        };
      };
    };

    aliases = {
      aliases = {
        dp = "deployments";
        sec = "v1/secrets";
        jo = "jobs";
        np = "networkpolicies";
        po = "v1/pods";
        svc = "v1/services";
      };
    };

    skins = {
      gruvbox-dark = {
        k9s = {
          body = {
            fgColor = "#ebdbb2";
            bgColor = "#282828";
            logoColor = "#fabd2f";
          };
          prompt = {
            fgColor = "#ebdbb2";
            bgColor = "#282828";
            suggestColor = "#fe8019";
          };
          info = {
            fgColor = "#83a598";
            sectionColor = "#ebdbb2";
          };
          dialog = {
            fgColor = "#ebdbb2";
            bgColor = "#282828";
            buttonFgColor = "#282828";
            buttonBgColor = "#fabd2f";
            buttonFocusFgColor = "#282828";
            buttonFocusBgColor = "#fe8019";
            labelFgColor = "#fe8019";
            fieldFgColor = "#ebdbb2";
          };
          frame = {
            border = {
              fgColor = "#665c54";
              focusColor = "#fe8019";
            };
            menu = {
              fgColor = "#ebdbb2";
              keyColor = "#fabd2f";
              numKeyColor = "#fe8019";
            };
            crumbs = {
              fgColor = "#282828";
              bgColor = "#83a598";
              activeColor = "#fabd2f";
            };
            status = {
              newColor = "#8ec07c";
              modifyColor = "#83a598";
              addColor = "#b8bb26";
              pendingColor = "#fabd2f";
              errorColor = "#fb4934";
              highlightColor = "#fe8019";
              killColor = "#d3869b";
              completedColor = "#928374";
            };
            title = {
              fgColor = "#ebdbb2";
              bgColor = "#282828";
              highlightColor = "#fe8019";
              counterColor = "#83a598";
              filterColor = "#d3869b";
            };
          };
          views = {
            charts = {
              bgColor = "#282828";
              defaultDialColors = [
                "#b8bb26"
                "#fb4934"
              ];
              defaultChartColors = [
                "#83a598"
                "#fe8019"
              ];
            };
            table = {
              fgColor = "#ebdbb2";
              bgColor = "#282828";
              cursorFgColor = "#282828";
              cursorBgColor = "#fabd2f";
              markColor = "#fe8019";
              header = {
                fgColor = "#fabd2f";
                bgColor = "#282828";
                sorterColor = "#8ec07c";
              };
            };
            xray = {
              fgColor = "#ebdbb2";
              bgColor = "#282828";
              cursorColor = "#3c3836";
              graphicColor = "#fabd2f";
              showIcons = false;
            };
            yaml = {
              keyColor = "#83a598";
              colonColor = "#928374";
              valueColor = "#ebdbb2";
            };
            logs = {
              fgColor = "#ebdbb2";
              bgColor = "#282828";
              indicator = {
                fgColor = "#282828";
                bgColor = "#83a598";
                toggleOnColor = "#b8bb26";
                toggleOffColor = "#928374";
              };
            };
          };
        };
      };
    };
  };
}
