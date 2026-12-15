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