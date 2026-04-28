output "cluster_id" {
  value = mongodbatlas_cluster.mongo_cluster.id
}

output "cluster_mongo_db_version" {
  value = mongodbatlas_cluster.mongo_cluster.mongo_db_major_version
}

output "mongo_uri" {
  value = mongodbatlas_cluster.mongo_cluster.mongo_uri
}

output "container_id" {
  value = mongodbatlas_cluster.mongo_cluster.container_id
}

output "mongo_uri_with_options" {
  value = mongodbatlas_cluster.mongo_cluster.mongo_uri_with_options
}