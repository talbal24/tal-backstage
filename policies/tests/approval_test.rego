package env0

# Run: opa test policies/approval policies/tests
# Kept outside policies/approval so env zero doesn't load it.

create_plan := {"resource_changes": [{"change": {"actions": ["create"]}}]}

delete_plan := {"resource_changes": [{"change": {"actions": ["delete"]}}]}

replace_plan := {"resource_changes": [{"change": {"actions": ["delete", "create"]}}]}

req(name, type, plan, approvers) := {
	"variables": {"env0": {"ENV0_ENVIRONMENT_NAME": name}},
	"deploymentRequest": {"type": type},
	"plan": plan,
	"approvers": approvers,
}

test_dev_create_is_auto_approved {
	count(allow) == 1 with input as req("svc-dev", "deploy", create_plan, [])
	count(pending) == 0 with input as req("svc-dev", "deploy", create_plan, [])
}

test_prod_create_needs_approval {
	count(pending) == 1 with input as req("svc-prod", "deploy", create_plan, [])
	count(allow) == 0 with input as req("svc-prod", "deploy", create_plan, [])
}

test_prod_create_allowed_after_approval {
	count(allow) == 1 with input as req("svc-prod", "deploy", create_plan, [{"name": "a"}])
	count(pending) == 0 with input as req("svc-prod", "deploy", create_plan, [{"name": "a"}])
}

test_dev_delete_needs_approval {
	count(pending) == 1 with input as req("svc-dev", "deploy", delete_plan, [])
	count(allow) == 0 with input as req("svc-dev", "deploy", delete_plan, [])
}

test_dev_replace_needs_approval {
	count(pending) == 1 with input as req("svc-dev", "deploy", replace_plan, [])
}

test_dev_destroy_needs_approval {
	count(pending) == 1 with input as req("svc-dev", "destroy", {"resource_changes": []}, [])
}
