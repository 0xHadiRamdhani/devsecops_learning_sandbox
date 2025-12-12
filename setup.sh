#!/bin/bash

# DevSecOps Learning Sandbox Setup Script
# This script sets up both frontend and backend for development

echo "🚀 Setting up DevSecOps Learning Sandbox..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    print_error "Node.js is not installed. Please install Node.js first."
    exit 1
fi

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    print_error "npm is not installed. Please install npm first."
    exit 1
fi

print_status "All prerequisites are installed!"

# Setup Backend
print_status "Setting up backend..."
cd backend || exit

print_status "Installing backend dependencies..."
npm install

print_status "Initializing database..."
npm run init-db

print_status "Backend setup complete!"
cd ..

# Setup Frontend
print_status "Setting up frontend..."
print_status "Installing Flutter dependencies..."
flutter pub get

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    print_status "Creating .env file from template..."
    cp .env.example .env
    print_warning "Please update .env file with your configuration"
fi

# Run Flutter doctor to check for issues
print_status "Running Flutter doctor..."
flutter doctor

print_status "Setup complete! 🎉"
print_status "To start the application:"
print_status "1. Start backend: cd backend && npm start"
print_status "2. Start frontend: flutter run"
print_status ""
print_status "For development:"
print_status "- Backend runs on: http://localhost:3000"
print_status "- Frontend runs on: http://localhost:8080"
print_status ""
print_warning "Don't forget to update the .env file with your configuration!"