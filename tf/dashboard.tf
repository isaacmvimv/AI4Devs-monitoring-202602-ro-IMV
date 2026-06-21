resource "datadog_dashboard" "ec2_dashboard" {
  title       = "LTI Project - EC2 Monitoring"
  description = "Dashboard para monitorizar las instancias EC2 del proyecto LTI"
  layout_type = "ordered"

  # --- Health & Status ---
  widget {
    group_definition {
      title       = "Instance Health"
      layout_type = "ordered"

      widget {
        query_value_definition {
          title = "Backend - CPU %"
          request {
            q          = "avg:aws.ec2.cpuutilization{name:lti-project-backend}"
            aggregator = "last"
            conditional_formats {
              comparator = "<"
              value      = 70
              palette    = "white_on_green"
            }
            conditional_formats {
              comparator = "<"
              value      = 90
              palette    = "white_on_yellow"
            }
            conditional_formats {
              comparator = ">="
              value      = 90
              palette    = "white_on_red"
            }
          }
          autoscale = true
          precision = 1
        }
      }

      widget {
        query_value_definition {
          title = "Frontend - CPU %"
          request {
            q          = "avg:aws.ec2.cpuutilization{name:lti-project-frontend}"
            aggregator = "last"
            conditional_formats {
              comparator = "<"
              value      = 70
              palette    = "white_on_green"
            }
            conditional_formats {
              comparator = "<"
              value      = 90
              palette    = "white_on_yellow"
            }
            conditional_formats {
              comparator = ">="
              value      = 90
              palette    = "white_on_red"
            }
          }
          autoscale = true
          precision = 1
        }
      }

      widget {
        check_status_definition {
          title   = "EC2 Status Checks"
          check   = "aws.ec2.host_status"
          grouping = "cluster"
          group_by = ["name"]
          tags     = ["name:lti-project-backend", "name:lti-project-frontend"]
        }
      }
    }
  }

  # --- CPU & Compute ---
  widget {
    group_definition {
      title       = "CPU & Compute"
      layout_type = "ordered"

      widget {
        timeseries_definition {
          title = "CPU Utilization"
          request {
            q            = "avg:aws.ec2.cpuutilization{name:lti-project-backend OR name:lti-project-frontend} by {host}"
            display_type = "line"
          }
        }
      }
    }
  }

  # --- Network ---
  widget {
    group_definition {
      title       = "Network"
      layout_type = "ordered"

      widget {
        timeseries_definition {
          title = "Network In"
          request {
            q            = "avg:aws.ec2.network_in{name:lti-project-backend OR name:lti-project-frontend} by {host}"
            display_type = "bars"
          }
        }
      }

      widget {
        timeseries_definition {
          title = "Network Out"
          request {
            q            = "avg:aws.ec2.network_out{name:lti-project-backend OR name:lti-project-frontend} by {host}"
            display_type = "bars"
          }
        }
      }
    }
  }

  # --- Disk I/O ---
  widget {
    group_definition {
      title       = "Disk I/O"
      layout_type = "ordered"

      widget {
        timeseries_definition {
          title = "Disk Read Bytes"
          request {
            q            = "avg:aws.ec2.disk_read_bytes{name:lti-project-backend OR name:lti-project-frontend} by {host}"
            display_type = "line"
          }
        }
      }

      widget {
        timeseries_definition {
          title = "Disk Write Bytes"
          request {
            q            = "avg:aws.ec2.disk_write_bytes{name:lti-project-backend OR name:lti-project-frontend} by {host}"
            display_type = "line"
          }
        }
      }
    }
  }
}
