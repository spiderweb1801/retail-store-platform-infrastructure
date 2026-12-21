# Outputs
output "pod_identity_agent_eksaddon_default_version" {
  value = data.aws_eks_addon_version.pia_default.version
}

output "pod_identity_agent_eksaddon_lastest_version" {
  value = data.aws_eks_addon_version.pia_latest.version
}
output "pod_identity_agent_eksaddon_arn" {
  value = aws_eks_addon.podidentity.arn
}

output "pod_identity_agent_eksaddon_id" {
  value = aws_eks_addon.podidentity.id
}