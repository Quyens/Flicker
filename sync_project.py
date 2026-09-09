import os
import uuid
import re

def generate_id():
    return uuid.uuid4().hex[:24].upper()

def sync_project():
    pbx_path = "Flicker.xcodeproj/project.pbxproj"
    with open(pbx_path, "r") as f:
        content = f.read()

    # Find all swift files in Flicker/
    all_files = []
    for root, dirs, files in os.walk("Flicker"):
        for file in files:
            if file.endswith(".swift"):
                rel_path = os.path.join(root, file)
                all_files.append((file, rel_path))

    # Parse existing file references
    existing_files = set(re.findall(r'path = "([^"]+)";', content))
    existing_files.update(re.findall(r'path = ([^;\s]+);', content))

    missing = []
    for fname, path in all_files:
        if path not in existing_files and fname not in existing_files:
            missing.append((fname, path))

    if not missing:
        print("All files are already tracked in Xcode project!")
        return

    print(f"Found {len(missing)} untracked files:")
    for fname, path in missing:
        print(f"  + {path}")

    # Build new entries
    build_files = []
    file_refs = []
    group_children = []
    sources_entries = []

    for fname, path in missing:
        file_ref_id = generate_id()
        build_file_id = generate_id()

        build_files.append(f"\t\t{build_file_id} /* {fname} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_ref_id} /* {fname} */; }};")
        file_refs.append(f'\t\t{file_ref_id} /* {fname} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = "{path}"; sourceTree = "<group>"; }};')
        group_children.append(f"\t\t\t\t{file_ref_id} /* {fname} */,")
        sources_entries.append(f"\t\t\t\t{build_file_id} /* {fname} in Sources */,")

    # Insert into PBXBuildFile section
    build_files_str = "\n".join(build_files) + "\n"
    content = content.replace("/* Begin PBXBuildFile section */\n", f"/* Begin PBXBuildFile section */\n{build_files_str}")

    # Insert into PBXFileReference section
    file_refs_str = "\n".join(file_refs) + "\n"
    content = content.replace("/* Begin PBXFileReference section */\n", f"/* Begin PBXFileReference section */\n{file_refs_str}")

    # Insert into main group children (right before end of children list)
    # Search for children list of main group
    group_pattern = r'(children = \(\n)([\s\S]*?)(\);[\s\S]*?sourceTree = "<group>";)'
    match = re.search(group_pattern, content)
    if match:
        existing_children = match.group(2)
        new_children = existing_children + "\n".join(group_children) + "\n"
        content = content[:match.start(2)] + new_children + content[match.end(2):]

    # Insert into Sources build phase
    sources_pattern = r'(isa = PBXSourcesBuildPhase;[\s\S]*?files = \(\n)([\s\S]*?)(\);[\s\S]*?runOnlyForDeploymentPostprocessing = 0;)'
    match2 = re.search(sources_pattern, content)
    if match2:
        existing_sources = match2.group(2)
        new_sources = existing_sources + "\n".join(sources_entries) + "\n"
        content = content[:match2.start(2)] + new_sources + content[match2.end(2):]

    with open(pbx_path, "w") as f:
        f.write(content)

    print("Successfully updated project.pbxproj!")

if __name__ == "__main__":
    sync_project()
