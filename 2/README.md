

## 1. Работа с Object Storage

Создание бакета и сохранение в него изображения:
```yaml
resource "yandex_storage_bucket" "test_bucket" {
    bucket = var.bucket_name
}

resource "yandex_storage_object" "cute_picture" {
    depends_on = [
        yandex_storage_bucket.test_bucket
    ] 

    bucket = var.bucket_name
    key    = var.image_name
    source = "images/${var.image_name}"
    acl    = "public-read"
}
```

Доступность в интернете достигается за счет применения параметра:
```yaml
acl    = "public-read"
```

Публичную ссылку на изображение получаю в output переменной:

![скрин](images/1.png)



## 2. Создание группы ВМ

Далее в файле [vm.tf](vm.tf) была создана группа ВМ:

```yaml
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
```

Для создания группы ВМ необходимо указать сервисный аккаунт (см. файл [service_account.tf](service_account.tf)) и выделить ему права на создание, изменение и редактирование ресурсов в каталоге:

```yaml
resource "yandex_iam_service_account" "public_group_sa" {
    name        = var.public_group_sa_name
    description = "Service account which linked to the group of VMs in public subnet"
}

resource "yandex_resourcemanager_folder_iam_member" "sa_editor" {
  folder_id     = var.folder_id
  role          = "editor"
  member        = "serviceAccount:${yandex_iam_service_account.public_group_sa.id}"
}
```

Созданные ВМ в группе:

![скрин](images/2.png)

Вывод страницы при обращении по публичному IP:

![скрин](images/3.png)




## 3. Сетевой балансировщик

Конфигурация сетевого балансировщика находится в файле [load_balancer.tf](load_balancer.tf). Там определяется целевая группа ВМ, на которую будет распространяься балансировка (определил с помощью динамического блока), затем она связывается непосредственно с ресурсов сетевого балансировщика.

Сетевой балансировщик в Yandex Cloud Console:

![скрин](images/4.png)

Теперь удалим часть ВМ из группы и попробуем обратиться по адресу сетевого балансировщика. Видим, что страница открывается:

![скрин](images/5.png)

![скрин](images/6.png)