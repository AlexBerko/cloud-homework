resource "yandex_iam_service_account" "public_group_sa" {
    name        = var.public_group_sa_name
    description = "Service account which linked to the group of VMs in public subnet"
}

resource "yandex_resourcemanager_folder_iam_member" "sa_editor" {
  folder_id     = var.folder_id
  role          = "editor"
  member        = "serviceAccount:${yandex_iam_service_account.public_group_sa.id}"
}