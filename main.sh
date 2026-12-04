#!/bin/bash

# EvidenceVault - Main Menu
# Repeat the menu until the user selects Exit

while true
do
    echo "======================================"
    echo "             EVIDENCEVAULT"
    echo "   Digital Evidence Management System"
    echo "======================================"
    echo "1. Create New Case"
    echo "2. Add Evidence"
    echo "3. Search Case / Evidence"
    echo "4. View All Records"
    echo "5. Backup Records"
    echo "6. Exit"
    echo "======================================"

    read -p "Enter your choice: " choice

    case $choice in
        1)
    echo "========== CREATE NEW CASE =========="

    read -p "Enter Case Title: " title
    read -p "Enter Case Date (YYYY-MM-DD): " date
    read -p "Enter Location: " location
    read -p "Enter Case Description: " description

    if [[ -z "$title" || -z "$date" || -z "$location" || -z "$description" ]]
    then
        echo "Error: All fields are required!"
        continue
    fi

# Generate a unique Case ID using current date and time
    case_id="CASE$(date +%Y%m%d%H%M%S)"

# Store the new case information in the cases file   
    echo "$case_id|$title|$date|$location|$description" >> data/cases.txt

    if [[ $? -eq 0 ]]
    then
        echo "Case created successfully!"
        echo "Your Case ID is: $case_id"
    else
        echo "Error: Could not save case!"
    fi
    ;;
        2)
    echo "========== ADD NEW EVIDENCE =========="

    read -p "Enter Case ID: " case_id

    if [[ -z "$case_id" ]]
    then
        echo "Error: Case ID cannot be empty!"
        continue
    fi

    if [[ ! -f data/cases.txt ]]
    then
        echo "Error: Case file not found!"
        continue
    fi

# Check whether the entered Case ID exists
    if ! grep -Fq "$case_id|" data/cases.txt
    then
        echo "Error: Invalid Case ID! Case not found."
        continue
    fi

    echo "Select Evidence Type:"
    echo "1. Photo"
    echo "2. Document"
    echo "3. Statement"
    echo "4. Other"

    read -p "Enter your choice: " type_choice

# Select the type of evidence using case statement
    case $type_choice in
        1) evidence_type="Photo" ;;
        2) evidence_type="Document" ;;
        3) evidence_type="Statement" ;;
        4) evidence_type="Other" ;;
        *)
            echo "Invalid Evidence Type!"
            continue
            ;;
    esac

    read -p "Enter Evidence Date (YYYY-MM-DD): " evidence_date
    read -p "Enter Evidence Description: " description

    if [[ -z "$evidence_date" || -z "$description" ]]
    then
        echo "Error: All fields are required!"
        continue
    fi

    touch data/evidence.txt

    if [[ $? -ne 0 ]]
    then
        echo "Error: Cannot create evidence file!"
        continue
    fi

# Generate a new Evidence ID based on existing records
    evidence_count=$(wc -l < data/evidence.txt)
    evidence_id="EVD$(printf "%03d" $((evidence_count + 1)))"

# Store the evidence information in the evidence file
    if echo "$evidence_id|$case_id|$evidence_type|$evidence_date|$description" >> data/evidence.txt
    then
        echo "Evidence added successfully!"
        echo "Evidence ID: $evidence_id"
    else
        echo "Error: Could not save evidence!"
    fi
    ;;
        
3)
# Search for a case or evidence using its ID
    echo "========== SEARCH CASE / EVIDENCE =========="
    echo "1. Search by Case ID"
    echo "2. Search by Evidence ID"

    read -p "Enter your choice: " search_choice
    read -p "Enter ID: " search_id

    if [[ -z "$search_id" ]]
    then
        echo "Error: ID cannot be empty!"
        continue
    fi

    case $search_choice in
        1)
        # Find the case and display its related evidence
            if [[ -f data/cases.txt ]] && grep -Eq "^${search_id}\\|" data/cases.txt
            then
                echo "Case Found:"
                grep -E "^${search_id}\\|" data/cases.txt

                if [[ -f data/evidence.txt ]] && grep -Fq "|$search_id|" data/evidence.txt
                then
                    echo "Related Evidence:"
                    grep -F "|$search_id|" data/evidence.txt
                else
                    echo "No evidence found for this case."
                fi
            else
                echo "Error: Case not found!"
            fi
            ;;

        2)
        # Find and display evidence using Evidence ID
            if [[ -f data/evidence.txt ]] && grep -Eq "^${search_id}\\|" data/evidence.txt
            then
                echo "Evidence Found:"
                grep -E "^${search_id}\\|" data/evidence.txt
            else
                echo "Error: Evidence not found!"
            fi
            ;;

        *)
            echo "Invalid search choice!"
            ;;
    esac
    ;;

       
4)
# Display all cases, all evidence, or evidence by Case ID
    echo "========== VIEW ALL RECORDS =========="
    echo "1. View All Cases"
    echo "2. View All Evidence"
    echo "3. View Evidence by Case ID"

    read -p "Enter your choice: " view_choice

    case $view_choice in
        1)
            echo "========== ALL CASES =========="

            if [[ -s data/cases.txt ]]
            then
            # Display all stored case records
                cat data/cases.txt
            else
                echo "No Case records found!"
            fi
            ;;

        2)
            echo "========== ALL EVIDENCE =========="

            if [[ -s data/evidence.txt ]]
            then
            # Display all stored evidence records
                cat data/evidence.txt
            else
                echo "No Evidence records found!"
            fi
            ;;

        3)
            read -p "Enter Case ID: " case_id

            if [[ -z "$case_id" ]]
            then
                echo "Error: Case ID cannot be empty!"
                continue
            fi

            if [[ ! -f data/cases.txt ]] || ! grep -Fq "$case_id|" data/cases.txt
            then
                echo "Error: Case not found!"
                continue
            fi
# Display the selected case and its related evidence
            echo "========== CASE INFORMATION =========="
            grep -F "$case_id|" data/cases.txt

            echo "========== RELATED EVIDENCE =========="

            if [[ -f data/evidence.txt ]] && grep -Fq "|$case_id|" data/evidence.txt
            then
                grep -F "|$case_id|" data/evidence.txt
            else
                echo "No Evidence found for this Case."
            fi
            ;;

        *)
            echo "Invalid choice!"
            ;;
    esac
    ;;

        
5)
# Create a backup of all case and evidence records
    echo "========== BACKUP RECORDS =========="

    if [[ ! -f data/cases.txt || ! -f data/evidence.txt ]]
    then
        echo "Error: Required data files are missing!"
        continue
    fi

    backup_dir="backup/backup_$(date +%Y%m%d_%H%M%S)"

    # Create a new directory with the current date and time
    if mkdir -p "$backup_dir"
    then
    # Copy case and evidence files into the backup folder
        if cp data/cases.txt data/evidence.txt "$backup_dir/"
        then
            echo "Backup created successfully!"
            echo "Backup Location: $backup_dir"
        else
            echo "Error: Backup failed!"
        fi 
    else
        echo "Error: Could not create backup folder!"
    fi
    ;;

        6)
            echo "Thank you for using EvidenceVault!"
            # Stop the menu loop and exit the program
            break
            ;;
        *)
        echo "Invalid choice! Please enter 1-6."
        ;;
    esac

    echo ""
done
