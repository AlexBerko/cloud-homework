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