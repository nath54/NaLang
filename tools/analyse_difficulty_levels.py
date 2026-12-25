"""
Script to analyze the difficulty distribution of the words of the dictionaries.
"""

# Import modules
from typing import Any

import os
import json
import sys


def open_sheet(sheet_path: str) -> dict[str, Any]:
    """
    Open a sheet.

    Args:
        sheet_path (str): Sheet path.

    Returns:
        dict[str, Any]: sheet data.
    """

    with open(sheet_path, "r", encoding="utf-8") as f:
        data: dict[str, Any] = json.load(f)

    return data


def analyse_sheet(sheet: dict[str, Any], crt_count: dict[int, int]) -> dict[int, int]:
    """
    Analyze the sheet.

    Args:
        sheet (dict[str, Any]): Sheet data.
        crt_count (dict[int, int]): Current count value.

    Returns:
        dict[int, int]: The next current count value.
    """

    for _elt_id, elt_data in sheet["elements"].items():

        elt_diff = elt_data.get("difficulty")
        if isinstance(elt_diff, int) and 0 <= elt_diff <= 100:
            crt_count[elt_diff] += 1

    return crt_count


def analyse_folder(folder_path: str) -> dict[int, int]:
    """
    Analyze a folder.

    Args:
        folder_path (str): Folder path

    Returns:
        dict[int, int]: Count of difficulty levels
    """

    # Initalize difficulty levels
    counts: dict[int, int] = {
        i: 0
        for i in range(101)
    }

    # Explore recursively the folders
    for root, _, files in os.walk(folder_path):

        for filename in sorted(files):
            if not filename.endswith(".json"):
                continue

            file_path = os.path.join(root, filename)
            sheet = open_sheet(file_path)
            if "elements" not in sheet:
                continue

            counts = analyse_sheet(sheet, counts)

    # Return final count
    return counts


def display_results(counts: dict[int, int]) -> None:
    """
    Display sheet result.

    Args:
        sheet (dict[int, int]): Sheet data
    """

    for i in range(101):
        print(f"Difficulty {i: 3d} = {counts[i]}")


def main():
    """
    Main entry point.
    """

    folder_path: str = sys.argv[1] if len(sys.argv) > 1 else "data/fiches"

    counts: dict[int, int] = analyse_folder(folder_path)

    display_results(counts)


# Main entry point
if __name__ == "__main__":
    main()
