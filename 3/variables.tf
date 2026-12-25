variable "authorized_key_path" {
  type        = string
  description = "https://yandex.cloud/ru/docs/iam/concepts/authorization/key"
}

variable "cloud_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/cloud/get-id"
}

variable "folder_id" {
  type        = string
  description = "https://cloud.yandex.ru/docs/resource-manager/operations/folder/get-id"
}

variable "default_zone" {
  type        = string
  description = "https://cloud.yandex.ru/docs/overview/concepts/geo-scope"
  default     = "ru-central1-a"
}


variable "vpc_network_name" {
  type        = string
  description = "The name of the VPC network resource."
  default     = "vpc_network"
}

variable "public_subnet_name" {
  type        = string
  description = "The name of the public VPC subnet resource."
  default     = "public"
}

variable "vpc_public_subnet_cidr" {
  type        = list(string)
  description = "https://cloud.yandex.ru/docs/vpc/operations/subnet-create"
  default     = ["192.168.10.0/24"]
}

variable "private_subnet_name" {
  type        = string
  description = "The name of the private VPC subnet resource."
  default     = "private"
}

variable "vpc_private_subnet_cidr" {
  type        = list(string)
  description = "https://cloud.yandex.ru/docs/vpc/operations/subnet-create"
  default     = ["192.168.20.0/24"]
}


# ------------------------------
#  VM settings
# ------------------------------

variable "vm_app_platform_id" {
  type        = string
  description = "https://yandex.cloud/ru/docs/compute/concepts/performance-levels"
  default     = "standard-v3"
}

variable "vm_cores" {
  type        = number
  description = "Number of CPU cores for the VM."
  default     = 2
}

variable "vm_memory" {
  type        = number
  description = "Amount of RAM in GB for the VM."
  default     = 2
}

variable "vm_core_fraction" {
  type        = number
  description = "Core fraction for guaranteed vCPU performance (5, 20, 50, 100)."
  default     = 20
}

variable "vm_is_preemptible" {
  type        = bool
  description = "Whether the VM should be preemptible (cheaper but can be terminated)."
  default     = true
}

variable "vm_ssh_key" {
  type        = string
  description = "SSH public key for VM access (example: 'ssh-rsa AAAAB...')"
  sensitive   = true
}

variable "public_nat_ip" {
  type        = string
  description = "Local IP address for the NAT VM in public subnet."
  default     = "192.168.10.254"
}

variable "vm_image_family" {
  type        = string
  description = "Family of the OS image (ubuntu-2004-lts, ubuntu-2204-lts, etc.)"
  default     = "ubuntu-2404-lts"
}


# ------------------------------
#  Storage settings
# ------------------------------

variable "bucket_name" {
  type        = string
  description = "The name of created bucket"
  default     = "alex2026-bucket"
}

variable "image_name" {
  type        = string
  description = "The name of image to store in ObjectStorage"
  default     = "jeff.jpg"
}


# ------------------------------
#  Public VM group settings
# ------------------------------

variable "public_vm_group_name" {
  type        = string
  description = "The name of instance_group in public subnet"
  default     = "public-instance-group"
}



# ------------------------------
#  Service account settings
# ------------------------------

variable "public_group_sa_name" {
  type        = string
  description = "The name of service account which linked to the group of VMs in public subnet"
  default     = "public-group-sa"
}


# ------------------------------
#  Load balancer settings
# ------------------------------

variable "target_group_name" {
  type        = string
  description = "The name target group used in load balancer"
  default     = "public-tg"
}

variable "network_lb_name" {
  type        = string
  description = "The name of load balancer used in public subnet"
  default     = "public-lb"
}