resource "yandex_storage_bucket" "test_bucket" {
    bucket = var.bucket_name

    server_side_encryption_configuration {
        rule {
            apply_server_side_encryption_by_default {
                kms_master_key_id = yandex_kms_symmetric_key.bucket_key.id
                sse_algorithm     = "aws:kms"
            }
        }
    }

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