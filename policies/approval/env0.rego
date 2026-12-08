package env0

# env zero approval policy for the demo project.
# - dev: approved automatically, unless the plan deletes resources.
# - prod, or any plan that deletes resources: needs one manual approval.
# Approval policies run on deploys and destroys only, never on PR plans.
# Environments are named "<service>-<environment>" by the discovery file.

environment_name := input.variables.env0.ENV0_ENVIRONMENT_NAME

is_prod {
	endswith(environment_name, "-prod")
}

is_dev {
	endswith(environment_name, "-dev")
}

destroys_resources {
	input.deploymentRequest.type == "destroy"
}

destroys_resources {
	input.deploymentRequest.type == "destroyResume"
}

# "delete" also appears in a replace (["delete", "create"]).
destroys_resources {
	input.plan.resource_changes[_].change.actions[_] == "delete"
}

needs_approval {
	is_prod
}

needs_approval {
	destroys_resources
}

has_approval {
	count(input.approvers) >= 1
}

# METADATA
# description: prod deployments and plans that delete resources need one approval
pending[format(rego.metadata.rule())] {
	needs_approval
	not has_approval
}

# METADATA
# description: approved by a reviewer
allow[format(rego.metadata.rule())] {
	needs_approval
	has_approval
}

# METADATA
# description: dev deployment with no deletes, approved automatically
allow[format(rego.metadata.rule())] {
	is_dev
	not needs_approval
}

format(meta) := meta.description
