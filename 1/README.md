### Задание 1. Yandex Cloud

В ходе выполнения задания была реализована конфигурация terraform по созданию двух подсетей: public и private.

О структуре файлов:
- [variables.tf](variables.tf) - содержит переменные проекта и объявляет значения по умолчанию (часть определена в файле terraform.tfstate, исключена из проекта).
- [vm.tf](vm.tf) - конфигурация виртуальных машин.
- [vpc.tf](vpc.tf) - конфигурация VPC и связанных объектов: подсети и таблица маршрутизации.

Созданные ресурсы:

![скрин](images/1.png)

![скрин](images/4.png)

![скрин](images/5.png)



Для настройки выхода в интернет на ВМ необходимо включить NAT:
```YAML
  network_interface {
    subnet_id           = yandex_vpc_subnet.public.id
    ip_address          = var.public_nat_ip
    nat                 = true
  }
```

Public ВМ имеет доступ в интернет:

![скрин](images/2.png)





Создание private subnet заключается не только в отключении nat, но также в добавлении отдельного ресурса `yandex_vpc_route_table` - таблица маршрутизации.  В качестве содержимого в таблице указываю правило - любой исходящий трафик (0.0.0.0/0) должен проходить через NAT (next_hop_address на IP ВМ c NAT):
```yaml
resource "yandex_vpc_route_table" "private-to-nat" {
  network_id = yandex_vpc_network.vpc-test.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    next_hop_address   = var.public_nat_ip
  }
}
```

Чтобы применить таблицу маршрутизации, ее необходимо связать с подсетью:
```yaml
resource "yandex_vpc_subnet" "private" {
    ...
    route_table_id = yandex_vpc_route_table.private-to-nat.id
}
```

Подключаюсь к ВМ из public подсети, и оттуда к ВМ из private подсети:
```bash
ssh -A ubuntu@<IP>
```

В результате конфигурации ВМ из private подсети имеет доступ в интернет:

![скрин](images/3.png)