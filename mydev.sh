#!/bin/bash

COMMAND=$1

# =========================
# Function: Migrations
# =========================
show_migrations() {
    if [ -d "database/migrations" ]; then
        files=(database/migrations/*.php)

        if [ ! -e "${files[0]}" ]; then
            echo "   ❌ No migrations found"
        else
            i=1
            for file in "${files[@]}"
            do
                name=$(basename "$file" .php)
                clean_name=$(echo "$name" | sed -E 's/^[0-9_]+//')
                echo "   $i. $clean_name"
                ((i++))
            done
        fi
    else
        echo "   ❌ No migrations folder"
    fi
    echo ""
}

# =========================
# Function: Seeders
# =========================
show_seeders() {
    if [ -d "database/seeders" ]; then
        files=(database/seeders/*.php)

        if [ ! -e "${files[0]}" ]; then
            echo "   ❌ No seeders found"
        else
            i=1
            for file in "${files[@]}"
            do
                name=$(basename "$file" .php)
                echo "   $i. $name"
                ((i++))
            done
        fi
    else
        echo "   ❌ No seeders folder"
    fi
    echo ""
}

# =========================
# Function: Database Info
# =========================
show_db() {
    if [ -f ".env" ]; then
        DB_NAME=$(grep '^DB_DATABASE=' .env | cut -d '=' -f2 | tr -d '"')
        DB_USER=$(grep '^DB_USERNAME=' .env | cut -d '=' -f2 | tr -d '"')
        DB_PASS=$(grep '^DB_PASSWORD=' .env | cut -d '=' -f2 | tr -d '"')

        echo "   1. Name : $DB_NAME"
        echo "   2. User : $DB_USER"
        echo ""

        if command -v mysql >/dev/null 2>&1; then
            echo "   📊 Tables:"
            i=1
            TABLES=$(MYSQL_PWD="$DB_PASS" mysql -u "$DB_USER" -D "$DB_NAME" -e "SHOW TABLES;" 2>/dev/null)

            echo "$TABLES" | tail -n +2 | while read table; do
                echo "      $i. $table"
                ((i++))
            done
        else
            echo "   ❌ MySQL not installed"
        fi
    else
        echo "   ❌ .env not found"
    fi
    echo ""
}

# =========================
# Function: DB Structure
# =========================
show_db_structure() {
    if [ -f ".env" ]; then
        DB_NAME=$(grep '^DB_DATABASE=' .env | cut -d '=' -f2 | tr -d '"')
        DB_USER=$(grep '^DB_USERNAME=' .env | cut -d '=' -f2 | tr -d '"')
        DB_PASS=$(grep '^DB_PASSWORD=' .env | cut -d '=' -f2 | tr -d '"')

        TABLES=$(MYSQL_PWD="$DB_PASS" mysql -u "$DB_USER" -D "$DB_NAME" -e "SHOW TABLES;" 2>/dev/null)

        i=1
        echo "$TABLES" | tail -n +2 | while read table; do
            echo ""
            echo "   $i. $table"

            COLUMNS=$(MYSQL_PWD="$DB_PASS" mysql -u "$DB_USER" -D "$DB_NAME" -e "DESCRIBE $table;" 2>/dev/null)

            echo "$COLUMNS" | tail -n +2 | while read col type null key default extra; do
                echo "      ├── $col ($type)"
            done

            ((i++))
        done
    else
        echo "   ❌ .env not found"
    fi
    echo ""
}

# =========================
# Function: Resources (NEW)
# =========================
show_resources() {
    if [ -d "resources" ]; then
        i=1

        for dir in resources/*/; do
            [ -d "$dir" ] || continue

            folder=$(basename "$dir")
            file_count=$(find "$dir" -type f | wc -l)

            echo "   $i. $folder ($file_count files)"

            find "$dir" -type f | while read file; do
                name=$(basename "$file")
                echo "      ├── $name"
            done

            echo ""
            ((i++))
        done
    else
        echo "   ❌ resources folder not found"
    fi

    echo ""
}

# =========================
# Function: Controllers
# =========================
show_controllers() {
    if [ -d "app/Http/Controllers" ]; then
        files=$(find app/Http/Controllers -type f -name "*.php")

        if [ -z "$files" ]; then
            echo "   ❌ No controllers found"
        else
            i=1
            echo "$files" | while read file; do
                name=$(basename "$file" .php)
                echo "   $i. $name"
                ((i++))
            done
        fi
    else
        echo "   ❌ Controllers folder not found"
    fi
    echo ""
}

# =========================
# Function: Models
# =========================
show_models() {
    if [ -d "app/Models" ]; then
        files=$(find app/Models -type f -name "*.php")

        if [ -z "$files" ]; then
            echo "   ❌ No models found"
        else
            i=1
            echo "$files" | while read file; do
                name=$(basename "$file" .php)
                echo "   $i. $name"
                ((i++))
            done
        fi
    else
        echo "   ❌ Models folder not found"
    fi
    echo ""
}

# =========================
# Function: Middleware
# =========================
show_middlewares() {
    if [ -d "app/Http/Middleware" ]; then
        files=$(find app/Http/Middleware -type f -name "*.php")

        if [ -z "$files" ]; then
            echo "   ❌ No middleware found"
        else
            i=1
            echo "$files" | while read file; do
                name=$(basename "$file" .php)
                echo "   $i. $name"
                ((i++))
            done
        fi
    else
        echo "   ❌ Middleware folder not found"
    fi
    echo ""
}

# =========================
# MAIN
# =========================
if [ "$1" = "all" ]; then
    echo "🚀 Project Overview"
    echo "==================="
    echo ""

    echo "1. 📦 Migrations"
    show_migrations

    echo "2. 🌱 Seeders"
    show_seeders

    echo "3. 🛢️ Database Info"
    show_db

    echo "4. 📊 Tables Structure"
    show_db_structure

    echo "5. 📁 Resources"
    show_resources

    echo "6. 🎮 Controllers"
    show_controllers

    echo "7. 📦 Models"
    show_models

    echo "8. 🛡️ Middleware"
    show_middlewares
fi

# =========================
# Help
# =========================
if [ -z "$1" ]; then
    echo "Usage: mydev all"
fi
