variable "name" {
  description = "Repository name, under the provider's owner"
  type        = string
}

variable "required_checks" {
  description = "CI check names that must pass before anything reaches the default branch, e.g. \"lint / lint\". Empty: no check required"
  type        = list(string)
  default     = []
}

variable "has_issues" {
  type    = bool
  default = true
}

variable "has_wiki" {
  type    = bool
  default = true
}
