

output "cwd" {
        value = path.cwd
}

output "path-mod" {
  value = path.module
}

output "path-root" {
value = path.root
}

output "null" {
  value = null_resource.null.id
}