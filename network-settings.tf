resource "meraki_network_traffic_analysis" "this" {
  count = var.traffic_analysis_mode != null ? 1 : 0

  network_id             = meraki_network.this.id
  mode                   = var.traffic_analysis_mode
  custom_pie_chart_items = []
}
