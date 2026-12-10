# Sports Card API Source

This folder contains the Laravel source files for my Sports Card API.

## Files

- Player.php and Card.php - Eloquent models
- User.php - User model for Sanctum authentication
- PlayerController.php - Player CRUD endpoints
- CardController.php - Card CRUD endpoints
- AuthController.php - Login, logout, and current user
- migrations/ - Players and cards table setup
- seeders/ - Sample sports card data and demo users
- routes/api.php - API routes
- public/test_client.html - Browser API tests

The setup.sh script creates the Laravel project and copies these files into it. The generated Laravel folder is not included in the submission.

The Laravel files are based on the Module 2 course examples and were adapted for my Project 1 Sports Card API.
