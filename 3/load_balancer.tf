resource "yandex_lb_target_group" "public_tg" {
  name = var.target_group_name

  dynamic "target" {
    for_each = yandex_compute_instance_group.public_group.instances
    content {
      subnet_id = yandex_vpc_subnet.public.id
      address   = target.value.network_interface.0.ip_address
    }
  }
}

resource "yandex_lb_network_load_balancer" "public_nlb" {
  name = var.network_lb_name

  listener {
    name = "http"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.public_tg.id

    healthcheck {
      name     = "http"
      interval = 2
      timeout  = 1
      unhealthy_threshold = 2
      healthy_threshold   = 2

      tcp_options {
        port = 80
      }
    }
  }
}