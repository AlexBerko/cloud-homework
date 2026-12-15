resource "yandex_vpc_network" "vpc-test" {
    name = var.vpc_network_name
}


#------------------------------
#  Public subnet
#------------------------------
resource "yandex_vpc_subnet" "public" {
    name           = var.public_subnet_name
    v4_cidr_blocks = var.vpc_public_subnet_cidr
    zone           = var.default_zone
    network_id     = yandex_vpc_network.vpc-test.id
}

#------------------------------
#  Private subnet
#------------------------------
resource "yandex_vpc_subnet" "private" {
    name           = var.private_subnet_name
    v4_cidr_blocks = var.vpc_private_subnet_cidr
    zone           = var.default_zone
    network_id     = yandex_vpc_network.vpc-test.id
    route_table_id = yandex_vpc_route_table.private-to-nat.id
}

resource "yandex_vpc_route_table" "private-to-nat" {
  network_id = yandex_vpc_network.vpc-test.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    next_hop_address   = var.public_nat_ip
  }
}

