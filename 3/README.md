В ходе выполнения задания был создан ключ в KMS:
```
resource "yandex_kms_symmetric_key" "bucket_key" {
    name              = "bucket-encryption-key"
    default_algorithm = "AES_256"
    rotation_period   = "8760h" # ротация раз в год
}
```

Далее ключ был связан с бакетом:
```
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
```


После применения и повторной загрузки изображения видим, что ключ применился:

![скрин](images/1.png)
