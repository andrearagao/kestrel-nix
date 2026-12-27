{
  ...
}:
{
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "gruvbox_dark_v2";
      theme_background = false;
      vim_keys = true;
      rounded_corners = true;
      proc_tree = true;
      proc_sorting = "cpu lazy";
      update_ms = 1000;
      shown_boxes = "cpu mem net proc";
    };
  };

  programs.bottom = {
    enable = true;
    settings = {
      flags = {
        basic = false;
        tree = true;
        group_processes = true;
        case_sensitive = false;
        whole_word = false;
        regex = true;
        process_memory_as_value = true;
        default_widget_type = "proc";
        rate = 1000;
      };
      styles = {
        cpu = {
          all_entry_color = "#ebdbb2";
          avg_entry_color = "#fe8019";
          cpu_core_colors = [
            "#fb4934"
            "#b8bb26"
            "#fabd2f"
            "#83a598"
            "#d3869b"
            "#8ec07c"
            "#fe8019"
          ];
        };
        memory = {
          ram_color = "#b8bb26";
          cache_color = "#8ec07c";
          swap_color = "#fabd2f";
          arc_color = "#83a598";
          gpu_colors = [
            "#d3869b"
            "#fe8019"
            "#fb4934"
          ];
        };
        network = {
          rx_color = "#8ec07c";
          tx_color = "#fe8019";
          rx_total_color = "#b8bb26";
          tx_total_color = "#fabd2f";
        };
        tables = {
          headers = {
            color = "#fabd2f";
            bold = true;
          };
        };
        graphs = {
          graph_color = "#928374";
          legend_text = {
            color = "#ebdbb2";
          };
        };
        widgets = {
          border_color = "#665c54";
          selected_border_color = "#fe8019";
          widget_title = {
            color = "#ebdbb2";
            bold = true;
          };
          text = {
            color = "#ebdbb2";
          };
          selected_text = {
            color = "#282828";
            bg_color = "#fabd2f";
            bold = true;
          };
          disabled_text = {
            color = "#7c6f64";
          };
        };
      };
    };
  };
}
