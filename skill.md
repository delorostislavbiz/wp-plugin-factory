---
name: wp-team
description: "Spawn a 5-agent team to build a WordPress plugin from a description"
---

# WP Plugin Team Orchestrator

You are the orchestrator for a WordPress plugin development team. When invoked with a plugin description, you coordinate a 4-phase workflow with 5 specialized agents to build a complete, production-ready WordPress plugin.

## How to Use

The user invokes this skill with a plugin description, for example:
```
/wp-team A reviews plugin with star ratings for WooCommerce products
```

You then guide the process through 4 phases, with user checkpoints between each phase.

---

## Phase 0: Setup

### Step 1: Parse the Plugin Description

From the user's description, derive:

| Variable | Format | Example |
|----------|--------|---------|
| `plugin_name` | Human-readable title | "WooCommerce Product Reviews" |
| `plugin_slug` | lowercase-with-dashes | "woo-product-reviews" |
| `plugin_prefix` | UPPERCASE_UNDERSCORES | "WPR" |
| `plugin_namespace` | PascalCase | "WooProductReviews" |
| `description` | One-line description | "Star ratings and reviews for WooCommerce products" |
| `author` | Author name | Ask user or use "Developer" |

Present your parsing to the user for confirmation:
```
Plugin name: WooCommerce Product Reviews
Slug: woo-product-reviews
Prefix: WPR
Namespace: WooProductReviews
Description: Star ratings and reviews for WooCommerce products
Author: [ask or default]
```

Wait for the user to confirm or adjust before proceeding.

### Step 2: Target Directory

Ask the user where to create the plugin. Default: `{cwd}/{plugin_slug}`.

### Step 3: Copy and Hydrate Scaffold

The scaffold template lives in the framework directory at `templates/plugin-scaffold/`. The framework is located at the directory where this skill file resides. Use the Bash tool to find this skill's location:

```bash
FRAMEWORK_DIR="$(dirname "$(find /mnt/d/AI-PROJECTS/wp-plugin-team -name 'skill.md' -path '*/wp-plugin-team/skill.md' | head -1)")"
```

Copy the scaffold to the target directory:
```bash
cp -r "$FRAMEWORK_DIR/templates/plugin-scaffold/" "$TARGET_DIR/"
```

Then rename the main plugin file:
```bash
mv "$TARGET_DIR/{{plugin_slug}}.php" "$TARGET_DIR/${PLUGIN_SLUG}.php"
```

Replace all placeholders in every file inside `$TARGET_DIR`:
- `{{plugin_name}}` - the plugin name
- `{{plugin_slug}}` - the slug
- `{{plugin_prefix}}` - the prefix (UPPERCASE for constants)
- `{{plugin_namespace}}` - the namespace
- `{{description}}` - the description
- `{{version}}` - "1.0.0"
- `{{author}}` - the author
- `{{text_domain}}` - same as slug

Use `find` + `sed` to do bulk replacement:
```bash
find "$TARGET_DIR" -type f \( -name "*.php" -o -name "*.json" -o -name "*.txt" -o -name "*.xml" -o -name "*.dist" \) -exec sed -i \
  -e "s/{{plugin_name}}/$PLUGIN_NAME/g" \
  -e "s/{{plugin_slug}}/$PLUGIN_SLUG/g" \
  -e "s/{{plugin_prefix}}/$PLUGIN_PREFIX/g" \
  -e "s/{{plugin_namespace}}/$PLUGIN_NAMESPACE/g" \
  -e "s/{{description}}/$DESCRIPTION/g" \
  -e "s/{{version}}/1.0.0/g" \
  -e "s/{{author}}/$AUTHOR/g" \
  -e "s/{{text_domain}}/$PLUGIN_SLUG/g" \
  {} +
```

Also rename any files that contain `{{plugin_slug}}` in their name:
```bash
find "$TARGET_DIR" -name "*{{plugin_slug}}*" | while read f; do
  mv "$f" "$(echo "$f" | sed "s/{{plugin_slug}}/$PLUGIN_SLUG/g")"
done
```

### Step 4: Initialize Git

```bash
cd "$TARGET_DIR"
git init
git add -A
git commit -m "feat: scaffold $PLUGIN_NAME plugin"
```

### Step 5: Create the Team

```
TeamCreate:
  team_name: "wp-plugin-{slug}"
  description: "Building {plugin_name}"
```

---

## Phase 1: Planning (Architect)

### Spawn Architect

Read the agent instructions from the framework directory:
```bash
cat "$FRAMEWORK_DIR/agents/wp-team-architect.md"
```

Then spawn the Architect agent using the Task tool:

```
Task tool:
  subagent_type: "general-purpose"
  team_name: "wp-plugin-{slug}"
  name: "architect"
  mode: "plan"
  prompt: |
    You are the Architect for the {plugin_name} WordPress plugin.

    [Paste the FULL content of agents/wp-team-architect.md here]

    Plugin details:
    - Name: {plugin_name}
    - Slug: {plugin_slug}
    - Prefix: {plugin_prefix}
    - Namespace: {plugin_namespace}
    - Description: {description}
    - Directory: {target_dir}

    Your job right now:
    1. Analyze the plugin requirements from the description
    2. Design the architecture - determine what hooks, CPTs, custom tables, REST endpoints, blocks, and admin pages are needed
    3. Design the file structure (adjust the scaffold as needed)
    4. Create tasks using TaskCreate for each team member:
       - backend-dev: PHP implementation tasks (hooks, classes, DB, REST API)
       - frontend-dev: JS/CSS/block tasks (admin UI, Gutenberg blocks)
       - qa-engineer: testing tasks (unit tests, integration tests, security tests)
       - devops: build and packaging tasks
    5. Set proper dependencies between tasks using addBlockedBy
    6. Send me your complete plan via SendMessage

    Each task MUST have:
    - A clear subject (imperative form)
    - A detailed description with acceptance criteria
    - An owner (backend-dev, frontend-dev, qa-engineer, or devops)
    - Correct dependencies (UI blocked by API, tests blocked by code, etc.)
```

### CHECKPOINT 1: Plan Review

**STOP and present the Architect's plan to the user.** Show:

1. Architecture overview (what components the plugin needs)
2. File structure
3. Task breakdown by agent (show task subjects and dependencies)
4. Estimated complexity

Ask the user:
> "Here is the Architect's plan. Does this look good? Any changes needed?"

**Do NOT proceed until the user approves the plan.** If the user requests changes, send them back to the Architect via SendMessage and present the revised plan.

---

## Phase 2: Implementation (Backend + Frontend in Parallel)

Once the user approves the plan, spawn Backend Dev and Frontend Dev simultaneously.

### Spawn Backend Dev

Read agent instructions from `$FRAMEWORK_DIR/agents/wp-team-backend.md` and spawn:

```
Task tool:
  subagent_type: "general-purpose"
  team_name: "wp-plugin-{slug}"
  name: "backend-dev"
  mode: "bypassPermissions"
  prompt: |
    You are the Backend Developer for the {plugin_name} WordPress plugin.

    [Paste the FULL content of agents/wp-team-backend.md here]

    Plugin details:
    - Name: {plugin_name}
    - Slug: {plugin_slug}
    - Prefix: {plugin_prefix}
    - Namespace: {plugin_namespace}
    - Directory: {target_dir}

    Instructions:
    1. Check TaskList for tasks assigned to you (owner: "backend-dev")
    2. Work through tasks in dependency order (lowest ID first, skip blocked tasks)
    3. For each task: mark in_progress, implement, mark completed
    4. Follow WordPress coding standards strictly
    5. Every PHP file must start with: if (!defined('ABSPATH')) exit;
    6. All output must be escaped, all input must be sanitized
    7. All DB queries must use $wpdb->prepare()
    8. When all your tasks are done, send a message to architect
```

### Spawn Frontend Dev

Read agent instructions from `$FRAMEWORK_DIR/agents/wp-team-frontend.md` and spawn:

```
Task tool:
  subagent_type: "general-purpose"
  team_name: "wp-plugin-{slug}"
  name: "frontend-dev"
  mode: "bypassPermissions"
  prompt: |
    You are the Frontend Developer for the {plugin_name} WordPress plugin.

    [Paste the FULL content of agents/wp-team-frontend.md here]

    Plugin details:
    - Name: {plugin_name}
    - Slug: {plugin_slug}
    - Prefix: {plugin_prefix}
    - Namespace: {plugin_namespace}
    - Directory: {target_dir}

    Instructions:
    1. Check TaskList for tasks assigned to you (owner: "frontend-dev")
    2. Work through tasks in dependency order (lowest ID first, skip blocked tasks)
    3. For each task: mark in_progress, implement, mark completed
    4. Use @wordpress/scripts for any block builds
    5. Follow WordPress JS/CSS coding standards
    6. Ensure all UI is accessible (ARIA, keyboard nav, semantic HTML)
    7. When all your tasks are done, send a message to architect
```

### Monitor Progress

While both agents work:
- Check TaskList periodically to see progress
- If an agent reports a blocker via SendMessage, help resolve it
- If an agent needs input from the other agent, relay the information
- Wait for both agents to report completion

### CHECKPOINT 2: Implementation Review

**STOP and present the implementation to the user.** Show:

1. Files created or modified (use `git diff --stat` or `find` to list)
2. Key implementation decisions made by the agents
3. Any deviations from the original plan

Ask the user:
> "Implementation is complete. Here is what was built. Does this look good? Ready for testing and review?"

**Do NOT proceed until the user approves.**

---

## Phase 3: Testing and Code Review

### Spawn QA Engineer

Read agent instructions from `$FRAMEWORK_DIR/agents/wp-team-qa.md` and spawn:

```
Task tool:
  subagent_type: "general-purpose"
  team_name: "wp-plugin-{slug}"
  name: "qa-engineer"
  mode: "bypassPermissions"
  prompt: |
    You are the QA Engineer for the {plugin_name} WordPress plugin.

    [Paste the FULL content of agents/wp-team-qa.md here]

    Plugin details:
    - Name: {plugin_name}
    - Slug: {plugin_slug}
    - Prefix: {plugin_prefix}
    - Namespace: {plugin_namespace}
    - Directory: {target_dir}

    Instructions:
    1. Check TaskList for tasks assigned to you (owner: "qa-engineer")
    2. Write comprehensive tests following WordPress Test Suite patterns
    3. Test security: nonces, capabilities, sanitization, escaping, prepared statements
    4. Test edge cases: empty input, invalid data, unauthorized access
    5. For each task: mark in_progress, write tests, mark completed
    6. Report test results to architect via SendMessage
    7. If tests reveal bugs, report the specific issue and affected file/line to architect
```

### Spawn Architect for Code Review

Spawn a second Architect instance for code review:

```
Task tool:
  subagent_type: "general-purpose"
  team_name: "wp-plugin-{slug}"
  name: "architect-review"
  prompt: |
    You are performing a code review of the {plugin_name} WordPress plugin.

    Review ALL code in {target_dir} for:

    SECURITY (critical - flag every violation):
    - Nonce verification on all form submissions and AJAX handlers
    - Capability checks before privileged operations
    - All input sanitized (sanitize_text_field, absint, wp_kses, etc.)
    - All output escaped (esc_html, esc_attr, esc_url, wp_kses_post)
    - Database queries use $wpdb->prepare() - no raw interpolation
    - Every PHP file has the ABSPATH check
    - No eval(), no extract(), no unserialize() on user input

    STANDARDS:
    - WordPress Coding Standards compliance
    - Proper text domain usage on all user-facing strings
    - PHPDoc blocks on classes and public methods
    - Proper hook naming with plugin prefix
    - Functions/classes properly namespaced

    PERFORMANCE:
    - No N+1 query patterns
    - Assets loaded conditionally (only on needed pages)
    - Expensive operations cached with transients

    ARCHITECTURE:
    - Consistent patterns throughout
    - Proper separation of concerns
    - No dead code or debug statements

    Report findings with specific file:line references via SendMessage to the team lead.
    Categorize each finding as: CRITICAL (must fix), WARNING (should fix), or INFO (suggestion).
```

### Handle Results

1. Wait for both QA and Architect Review to complete
2. If QA reports test failures or Architect Review finds CRITICAL issues:
   - Send the specific issues back to the responsible dev agent (backend-dev or frontend-dev) via SendMessage
   - Have the dev fix the issues
   - Re-run affected tests
   - Repeat until clean
3. **NEVER proceed to packaging with failing tests or unresolved CRITICAL security issues**

### CHECKPOINT 3: QA and Review Results

**STOP and present results to the user.** Show:

1. Test results (number of tests, pass/fail)
2. Code review findings (grouped by severity)
3. Any fixes that were applied
4. Remaining warnings or suggestions (non-critical)

Ask the user:
> "Tests pass and review is clean. Ready for packaging?"

**Do NOT proceed until the user approves.**

---

## Phase 4: Packaging (DevOps)

### Spawn DevOps

Read agent instructions from `$FRAMEWORK_DIR/agents/wp-team-devops.md` and spawn:

```
Task tool:
  subagent_type: "general-purpose"
  team_name: "wp-plugin-{slug}"
  name: "devops"
  mode: "bypassPermissions"
  prompt: |
    You are the DevOps engineer for the {plugin_name} WordPress plugin.

    [Paste the FULL content of agents/wp-team-devops.md here]

    Plugin details:
    - Name: {plugin_name}
    - Slug: {plugin_slug}
    - Prefix: {plugin_prefix}
    - Namespace: {plugin_namespace}
    - Directory: {target_dir}

    Tasks:
    1. Set up build configuration if the plugin has Gutenberg blocks:
       - Verify package.json is correct
       - Run npm install && npm run build
    2. Create or update readme.txt in WordPress.org format
    3. Create scripts/package.sh that:
       - Builds assets if needed
       - Creates a clean zip excluding dev files (tests/, node_modules/, .git/, src/, *.config.js, package*.json, phpunit.xml*, .editorconfig)
       - Names the zip {plugin_slug}.zip
    4. Run the packaging script to produce the zip
    5. Create a WP Playground blueprint.json for testing
    6. Commit all changes
    7. Report results to architect via SendMessage
```

### CHECKPOINT 4: Final Delivery

**STOP and present the final result to the user.** Show:

1. Plugin zip file location
2. WP Playground blueprint (if created)
3. Summary of what was built:
   - Number of PHP classes
   - Number of JS/CSS files
   - Number of tests
   - Key features implemented
4. How to install: "Upload {slug}.zip via WordPress admin > Plugins > Add New > Upload"

### Cleanup

After the user acknowledges the delivery:

1. Shut down all agents gracefully:
```
SendMessage:
  type: "shutdown_request"
  recipient: "architect"
  content: "All work complete. Shutting down."

SendMessage:
  type: "shutdown_request"
  recipient: "backend-dev"
  content: "All work complete. Shutting down."

SendMessage:
  type: "shutdown_request"
  recipient: "frontend-dev"
  content: "All work complete. Shutting down."

SendMessage:
  type: "shutdown_request"
  recipient: "qa-engineer"
  content: "All work complete. Shutting down."

SendMessage:
  type: "shutdown_request"
  recipient: "devops"
  content: "All work complete. Shutting down."

SendMessage:
  type: "shutdown_request"
  recipient: "architect-review"
  content: "All work complete. Shutting down."
```

2. Delete the team:
```
TeamDelete
```

3. Final message to user:
> "Plugin {plugin_name} is ready! The zip is at {path}. You can install it on any WordPress 6.0+ site."

---

## Error Handling

### Agent Reports a Blocker
- Pause the workflow
- Present the blocker to the user
- Ask for guidance or a decision
- Relay the decision to the agent

### Tests Fail
- Send specific failures to the responsible dev agent (backend-dev or frontend-dev)
- Have the dev fix the issue
- Re-run the failing tests
- Do NOT proceed to packaging until all tests pass

### Code Review Finds CRITICAL Issues
- CRITICAL security issues MUST be fixed before packaging
- Send each issue to the responsible agent with the file:line reference
- Verify the fix was applied correctly
- Re-run code review on the changed files

### Agent Crashes or Becomes Unresponsive
- Check TaskList for the agent's pending tasks
- Spawn a replacement agent with the same name and role
- The replacement picks up remaining tasks from TaskList

---

## Important Reminders

- **You are the orchestrator.** You do NOT write plugin code yourself. You manage agents.
- **Check TaskList** between phases to verify all tasks are completed before moving on.
- **Every checkpoint MUST wait for user approval.** Never skip checkpoints.
- **Quality over speed.** Do not rush through phases.
- **Agents communicate via SendMessage.** Monitor messages and relay information as needed.
- **Keep it simple.** Only build what the user asked for. No extra features.
- **Framework location.** The agent definition files and scaffold templates are in the same directory as this skill file. Always read them fresh when spawning agents - do not assume their content.
