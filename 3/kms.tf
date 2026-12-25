resource "yandex_kms_symmetric_key" "bucket_key" {
    name              = "bucket-encryption-key"
    default_algorithm = "AES_256"
    rotation_period   = "8760h" # ротация раз в год
}