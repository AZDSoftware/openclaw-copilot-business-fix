#!/usr/bin/env python3
"""
Ensures github-copilot.baseUrl is set correctly in openclaw.json.
Only writes if the value is missing or wrong — all other config is untouched.

Usage:
  python3 ensure-copilot-baseurl.py [--account-tier TIER]

Account tiers:
  business (default): https://api.business.githubcopilot.com
  enterprise: https://api.enterprise.githubcopilot.com
  individual: https://api.individual.githubcopilot.com

This script is idempotent and safe to run multiple times.
Exit code is always 0 — never blocks startup.
"""
import json
import os
import sys
import argparse


def main():
    parser = argparse.ArgumentParser(
        description="Ensure GitHub Copilot baseUrl is configured in openclaw.json"
    )
    parser.add_argument(
        "--account-tier",
        choices=["business", "enterprise", "individual"],
        default="business",
        help="GitHub Copilot account tier (default: business)",
    )
    args = parser.parse_args()

    tier_to_url = {
        "business": "https://api.business.githubcopilot.com",
        "enterprise": "https://api.enterprise.githubcopilot.com",
        "individual": "https://api.individual.githubcopilot.com",
    }
    required_baseurl = tier_to_url[args.account_tier]

    config_path = os.path.expanduser("~/.openclaw/openclaw.json")

    try:
        # Load existing config if it exists
        if os.path.exists(config_path):
            with open(config_path, "r") as f:
                data = json.load(f)
        else:
            data = {}

        # Navigate/create the nested structure
        models = data.setdefault("models", {})
        providers = models.setdefault("providers", {})
        copilot = providers.setdefault("github-copilot", {})

        # Check if already correct
        if copilot.get("baseUrl") == required_baseurl:
            print("[ensure-copilot-baseurl] OK")
            sys.exit(0)

        # Set/update the baseUrl
        copilot["baseUrl"] = required_baseurl
        copilot.setdefault("models", [])

        # Write back to file
        os.makedirs(os.path.dirname(config_path), exist_ok=True)
        with open(config_path, "w") as f:
            json.dump(data, f, indent=2)

        print(
            f"[ensure-copilot-baseurl] Patched github-copilot.baseUrl → {required_baseurl}"
        )
        sys.exit(0)

    except Exception as e:
        print(f"[ensure-copilot-baseurl] ERROR: {e}", file=sys.stderr)
        # Never block startup
        sys.exit(0)


if __name__ == "__main__":
    main()
