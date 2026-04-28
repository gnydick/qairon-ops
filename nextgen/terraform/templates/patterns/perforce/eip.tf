resource "aws_eip" "helix_eip" {
  vpc = true
}

resource "aws_eip" "swarm_eip" {
  vpc = true
}