#--------------------------------------------------------------
# Public VM
#--------------------------------------------------------------

resource "yandex_compute_instance" "vm-public-nat" {
  name          = "vm_public_nat"
  platform_id   = var.vm_app_platform_id
  zone          = var.default_zone

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory
    core_fraction = var.vm_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = "fd80mrhj8fl2oe87o4e1"
      size     = 20
    }
  }

  scheduling_policy {
    preemptible = var.vm_is_preemptible
  }

  network_interface {
    subnet_id           = yandex_vpc_subnet.public.id
    ip_address          = var.public_nat_ip
    nat                 = true
  }

  metadata = {
    serial-port-enable = false
    ssh-keys           = "ubuntu:${var.vm_ssh_key}"
  }
}


data "yandex_compute_image" "ubuntu" {
  family = var.vm_image_family
}

resource "yandex_compute_instance" "vm-public" {
  name          = "vm_public"
  platform_id   = var.vm_app_platform_id
  zone          = var.default_zone

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory
    core_fraction = var.vm_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
    }
  }

  scheduling_policy {
    preemptible = var.vm_is_preemptible
  }

  network_interface {
    subnet_id           = yandex_vpc_subnet.public.id
    nat                 = true
  }

  metadata = {
    serial-port-enable = false
    ssh-keys           = "ubuntu:${var.vm_ssh_key}"
  }
}


#--------------------------------------------------------------
# Private VM
#--------------------------------------------------------------

resource "yandex_compute_instance" "vm-private" {
  name          = "vm_private"
  platform_id   = var.vm_app_platform_id
  zone          = var.default_zone

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory
    core_fraction = var.vm_core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.image_id
    }
  }

  scheduling_policy {
    preemptible = var.vm_is_preemptible
  }

  network_interface {
    subnet_id           = yandex_vpc_subnet.private.id
    nat                 = false
  }

  metadata = {
    serial-port-enable = false
    ssh-keys           = "ubuntu:${var.vm_ssh_key}"
  }
}



#--------------------------------------------------------------
# Public VM group
#--------------------------------------------------------------

resource "yandex_compute_instance_group" "public_group" {
  name                = var.public_vm_group_name
  service_account_id  = yandex_iam_service_account.public_group_sa.id
  deletion_protection = false
  instance_template {
    platform_id = var.vm_app_platform_id
    resources {
      cores         = var.vm_cores
      memory        = var.vm_memory
      core_fraction = var.vm_core_fraction
    }

    boot_disk {
      initialize_params {
        image_id = "fd827b91d99psvq5fjit"
        size     = 20
      }
    }

    network_interface {
      network_id = yandex_vpc_network.vpc-test.id
      subnet_ids = [yandex_vpc_subnet.public.id]
      nat        = true
    }

    metadata = {
      serial-port-enable  = false
      ssh-keys            = "ubuntu:${var.vm_ssh_key}"
      user-data           = templatefile("${path.module}/cloud-init.yml", {
                            ssh_key = var.vm_ssh_key,
                            image_url = "https://storage.yandexcloud.net/${var.bucket_name}/${var.image_name}"
                          })
    }
  }

  scale_policy {
    fixed_scale {
      size = 3
    }
  }

  allocation_policy {
    zones = [var.default_zone]
  }

  health_check {
    interval = 30
    timeout  = 10
    tcp_options {
      port = 80
    }
  }

  deploy_policy {
    max_unavailable = 2
    max_creating    = 2
    max_expansion   = 2
    max_deleting    = 2
  }


  depends_on = [
    yandex_resourcemanager_folder_iam_member.sa_editor,
  ]
}
