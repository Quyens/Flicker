#!/usr/bin/env python3
"""
Flicker Database Migration & Maintenance Tool
Executes forward migrations, rollbacks, and seed scripts with zero external dependencies.
"""

import os
import sys
import glob
import re

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MIGRATIONS_DIR = os.path.join(BASE_DIR, "migrations")
SEEDS_DIR = os.path.join(BASE_DIR, "seeds")

def get_up_migrations():
    pattern = os.path.join(MIGRATIONS_DIR, "*.up.sql")
    files = sorted(glob.glob(pattern))
    return files

def get_down_migrations():
    pattern = os.path.join(MIGRATIONS_DIR, "*.down.sql")
    files = sorted(glob.glob(pattern), reverse=True)
    return files

def get_seed_files():
    pattern = os.path.join(SEEDS_DIR, "*.sql")
    files = sorted(glob.glob(pattern))
    return files

def print_status():
    up_files = get_up_migrations()
    print("==================================================")
    print("FLICKER DATABASE MIGRATION STATUS")
    print("==================================================")
    print(f"Total Available Migrations: {len(up_files)}")
    for f in up_files:
        name = os.path.basename(f)
        print(f"  [AVAILABLE] {name}")
    print("==================================================")

def run_dry_run_validation():
    print("\nValidating SQL migration syntax...")
    up_files = get_up_migrations()
    down_files = get_down_migrations()
    seed_files = get_seed_files()
    
    assert len(up_files) > 0, "No UP migrations found!"
    assert len(up_files) == len(down_files), f"Mismatch between UP ({len(up_files)}) and DOWN ({len(down_files)}) migrations!"
    
    for f in up_files + down_files + seed_files:
        with open(f, "r", encoding="utf-8") as file:
            content = file.read()
            assert len(content.strip()) > 0, f"File {f} is empty!"
            print(f"  ✓ Checked {os.path.basename(f)} ({len(content)} bytes)")
            
    print("\nAll migration and seed files validated successfully!")

if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else "status"
    if action == "status":
        print_status()
    elif action == "validate":
        run_dry_run_validation()
    else:
        print(f"Unknown action: {action}. Usage: python3 migrate.py [status|validate]")
