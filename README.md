# Blog Application with JWT Authentication

A Ruby on Rails API-only blog application with custom JWT authentication using RSA encryption. Users can register, login, and create/manage their blog posts.

## Features

- ✅ Custom JWT implementation from scratch using RSA-256
- ✅ User registration and authentication
- ✅ Secure password hashing with BCrypt
- ✅ Public/Private RSA key pair for token signing
- ✅ CRUD operations for blog posts
- ✅ User-specific post management
- ✅ Token-based authorization
- ✅ PostgreSQL database
- ✅ RESTful API design

## Tech Stack

- **Ruby**: 3.x
- **Rails**: 7.x
- **Database**: PostgreSQL
- **Authentication**: Custom JWT with RSA-256
- **Password Encryption**: BCrypt

## Prerequisites

Before you begin, ensure you have the following installed:

- Ruby (3.0 or higher)
- Rails (7.0 or higher)
- PostgreSQL
- OpenSSL (for generating RSA keys)

## Installation & Setup

### Step 1: Clone the Repository

```bash
git clone https://github.com/yourusername/blog_app.git
cd blog_app
```

### Step 2: Install Dependencies

```bash
bundle install
```

### Step 3: Generate RSA Keys

Create the keys directory and generate RSA key pair:

```bash
# Create keys directory
mkdir -p config/keys

# Generate RSA private key (2048 bits)
openssl genrsa -out config/keys/private_key.pem 2048

# Generate RSA public key from private key
openssl rsa -in config/keys/private_key.pem -pubout -out config/keys/public_key.pem
```

**Important:** The keys are gitignored by default for security. You'll need to generate new keys for each environment.

### Step 4: Database Setup

```bash
# Create database
rails db:create

# Run migrations
rails db:migrate

# (Optional) Seed database with sample data
rails db:seed
```

### Step 5: Start the Server

```bash
rails server
```

The API will be available at `http://localhost:3000`

## Project Structure

```
blog_app/
├── app/
│   ├── controllers/
│   │   ├── concerns/
│   │   │   └── authentication.rb          # Authentication concern
│   │   ├── authentication_controller.rb   # Register/Login
│   │   ├── users_controller.rb            # User profile management
│   │   └── posts_controller.rb            # Blog posts CRUD
│   └── models/
│       ├── user.rb                        # User model
│       └── post.rb                        # Post model
├── config/
│   ├── keys/
│   │   ├── private_key.pem                # RSA private key (gitignored)
│   │   └── public_key.pem                 # RSA public key (gitignored)
│   └── routes.rb                          # API routes
├── lib/
│   └── json_web_token.rb                  # Custom JWT implementation
└── db/
    └── migrate/
        ├── create_users.rb
        └── create_posts.rb
```

## API Documentation

### Base URL
```
http://localhost:3000
```

### Authentication Endpoints

#### 1. Register a New User

**Endpoint:** `POST /auth/register`

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```

**Response (201 Created):**
```json
{
  "message": "User created successfully",
  "token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  }
}
```

**Error Response (422 Unprocessable Entity):**
```json
{
  "errors": [
    "Email has already been taken",
    "Password is too short (minimum is 6 characters)"
  ]
}
```

---

#### 2. Login

**Endpoint:** `POST /auth/login`

**Request Body:**
```json
{
  "email": "john@example.com",
  "password": "password123"
}
```

**Response (200 OK):**
```json
{
  "message": "Login successful",
  "token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  }
}
```

**Error Response (401 Unauthorized):**
```json
{
  "error": "Invalid email or password"
}
```

---

### User Profile Endpoints

**Note:** All user endpoints require authentication. Include the JWT token in the Authorization header:
```
Authorization: Bearer YOUR_JWT_TOKEN
```

#### 3. Get Current User Profile

**Endpoint:** `GET /users/profile`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200 OK):**
```json
{
  "id": 1,
  "name": "John Doe",
  "email": "john@example.com",
  "created_at": "2025-10-12T10:30:00.000Z"
}
```

---

#### 4. Update User Profile

**Endpoint:** `PUT /users/profile`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
```

**Request Body:**
```json
{
  "name": "John Updated",
  "email": "john.updated@example.com",
  "password": "newpassword123",
  "password_confirmation": "newpassword123"
}
```

**Response (200 OK):**
```json
{
  "message": "Profile updated successfully",
  "user": {
    "id": 1,
    "name": "John Updated",
    "email": "john.updated@example.com"
  }
}
```

---

### Blog Post Endpoints

**Note:** All post endpoints require authentication.

#### 5. Get All Posts

**Endpoint:** `GET /posts`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "title": "My First Blog Post",
    "content": "This is the content of my first blog post",
    "created_at": "2025-10-12T10:30:00.000Z",
    "updated_at": "2025-10-12T10:30:00.000Z",
    "author": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
]
```

---

#### 6. Get Single Post

**Endpoint:** `GET /posts/:id`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200 OK):**
```json
{
  "id": 1,
  "title": "My First Blog Post",
  "content": "This is the content of my first blog post",
  "created_at": "2025-10-12T10:30:00.000Z",
  "updated_at": "2025-10-12T10:30:00.000Z",
  "author": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  }
}
```

**Error Response (404 Not Found):**
```json
{
  "error": "Post not found"
}
```

---

#### 7. Get Current User's Posts

**Endpoint:** `GET /posts/my_posts`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "title": "My First Blog Post",
    "content": "This is the content of my first blog post",
    "created_at": "2025-10-12T10:30:00.000Z",
    "updated_at": "2025-10-12T10:30:00.000Z",
    "author": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
]
```

---

#### 8. Create a New Post

**Endpoint:** `POST /posts`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json
```

**Request Body:**
```json
{
  "title": "My New Blog Post",
  "content": "This is the content of my new blog post. It can be as long as you want!"
}
```

**Response (201 Created):**
```json
{
  "message": "Post created successfully",
  "post": {
    "id": 2,
    "title": "My New Blog Post",
    "content": "This is the content of my new blog post. It can be as long as you want!",
    "created_at": "2025-10-12T11:00:00.000Z",
    "updated_at": "2025-10-12T11:00:00.000Z",
    "author": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
}
```

**Error Response (422 Unprocessable Entity):**
```json
{
  "errors": [
    "Title can't be blank",
    "Content can't be blank"
  ]
}
```

---

#### 9. Update a Post

**Endpoint:** `PUT /posts/:id`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
Content-Type: application/json
```

**Request Body:**
```json
{
  "title": "Updated Title",
  "content": "Updated content here"
}
```

**Response (200 OK):**
```json
{
  "message": "Post updated successfully",
  "post": {
    "id": 1,
    "title": "Updated Title",
    "content": "Updated content here",
    "created_at": "2025-10-12T10:30:00.000Z",
    "updated_at": "2025-10-12T11:30:00.000Z",
    "author": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
}
```

**Error Response (403 Forbidden):**
```json
{
  "error": "You are not authorized to update this post"
}
```

---

#### 10. Delete a Post

**Endpoint:** `DELETE /posts/:id`

**Headers:**
```
Authorization: Bearer YOUR_JWT_TOKEN
```

**Response (200 OK):**
```json
{
  "message": "Post deleted successfully"
}
```

**Error Response (403 Forbidden):**
```json
{
  "error": "You are not authorized to delete this post"
}
```

---

## Testing with cURL

### Register a user:
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }'
```

### Login:
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "password123"
  }'
```

### Create a post (replace TOKEN with your JWT):
```bash
curl -X POST http://localhost:3000/posts \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "My First Post",
    "content": "This is my first blog post!"
  }'
```

### Get all posts:
```bash
curl -X GET http://localhost:3000/posts \
  -H "Authorization: Bearer TOKEN"
```

## Testing with Postman

### Setting Up Postman Collection

1. **Create a new Collection** called "Blog API"

2. **Set up Environment Variable for Token:**
   - Create a new environment
   - Add variable: `auth_token`

3. **Auto-save Token after Login/Register:**
   - In your login/register request, go to the "Tests" tab
   - Add this script:
   ```javascript
   var jsonData = pm.response.json();
   if (jsonData.token) {
       pm.environment.set("auth_token", jsonData.token);
   }
   ```

4. **Use Token in Protected Routes:**
   - In the Authorization tab, select "Bearer Token"
   - Token value: `{{auth_token}}`

### Sample Postman Requests

**Collection Structure:**
```
📁 Blog API
├── 📁 Authentication
│   ├── Register
│   └── Login
├── 📁 User Profile
│   ├── Get Profile
│   └── Update Profile
└── 📁 Posts
    ├── Get All Posts
    ├── Get My Posts
    ├── Get Single Post
    ├── Create Post
    ├── Update Post
    └── Delete Post
```

## Error Codes

| Status Code | Description |
|-------------|-------------|
| 200 | OK - Request successful |
| 201 | Created - Resource created successfully |
| 400 | Bad Request - Invalid request format |
| 401 | Unauthorized - Missing or invalid token |
| 403 | Forbidden - Not authorized to perform action |
| 404 | Not Found - Resource not found |
| 422 | Unprocessable Entity - Validation errors |
| 500 | Internal Server Error |

## Security Features

### JWT Token Structure

The JWT token consists of three parts separated by dots:
```
header.payload.signature
```

**Header:**
```json
{
  "alg": "RS256",
  "typ": "JWT"
}
```

**Payload:**
```json
{
  "user_id": 1,
  "exp": 1728835200
}
```

**Signature:**
- Created using RSA-256 algorithm
- Signed with private key
- Verified with public key

### Token Expiration

- Default expiration: 24 hours from creation
- Expired tokens will return 401 Unauthorized
- User must login again to get a new token

### Password Security

- Passwords are hashed using BCrypt
- Minimum password length: 6 characters
- Password confirmation required during registration

## Database Schema

### Users Table
| Column | Type | Constraints |
|--------|------|-------------|
| id | integer | Primary Key |
| name | string | Not Null |
| email | string | Not Null, Unique |
| password_digest | string | Not Null |
| created_at | datetime | Not Null |
| updated_at | datetime | Not Null |

### Posts Table
| Column | Type | Constraints |
|--------|------|-------------|
| id | integer | Primary Key |
| title | string | Not Null |
| content | text | Not Null |
| user_id | integer | Foreign Key (users) |
| created_at | datetime | Not Null |
| updated_at | datetime | Not Null |

### Relationships
- User has many Posts
- Post belongs to User

## How JWT Authentication Works

1. **User Registration/Login:**
   - User sends credentials
   - Server validates and creates JWT token
   - Token is signed with RSA private key
   - Token is returned to client

2. **Making Authenticated Requests:**
   - Client includes token in Authorization header
   - Server extracts token from header
   - Server verifies token signature with RSA public key
   - Server checks token expiration
   - Server retrieves user from token payload
   - Request proceeds if valid

3. **Token Structure:**
   ```
   Authorization: Bearer eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoxLCJleHAiOjE3Mjg4MzUyMDB9.signature
   ```

## Environment Setup

### Development
```bash
RAILS_ENV=development rails server
```

### Production Considerations

1. **Generate new RSA keys for production**
2. **Set environment variables:**
   ```bash
   export RAILS_ENV=production
   export SECRET_KEY_BASE=$(rails secret)
   ```
3. **Update database.yml for production database**
4. **Enable HTTPS in production**
5. **Update CORS settings for specific origins**

## Troubleshooting

### Common Issues

**Issue: "Can't connect to database"**
```bash
# Check PostgreSQL is running
sudo service postgresql status

# Start PostgreSQL if not running
sudo service postgresql start

# Recreate database
rails db:drop db:create db:migrate
```

**Issue: "Private/Public key not found"**
```bash
# Regenerate keys
mkdir -p config/keys
openssl genrsa -out config/keys/private_key.pem 2048
openssl rsa -in config/keys/private_key.pem -pubout -out config/keys/public_key.pem
```

**Issue: "Token verification failed"**
- Ensure keys are generated correctly
- Check token format in Authorization header
- Verify token hasn't expired (24 hours)

**Issue: "ArgumentError: verify_authenticity_token"**
- Make sure you're using `ActionController::API` not `ActionController::Base`
- Remove any `skip_before_action :verify_authenticity_token` lines

## Running Tests

```bash
# Run all tests
rails test

# Run specific test file
rails test test/controllers/posts_controller_test.rb
```

## Deployment

### Heroku Deployment

1. **Install Heroku CLI**
2. **Create Heroku app:**
   ```bash
   heroku create your-app-name
   ```

3. **Add PostgreSQL:**
   ```bash
   heroku addons:create heroku-postgresql:hobby-dev
   ```

4. **Generate keys on Heroku:**
   ```bash
   heroku run bash
   mkdir -p config/keys
   openssl genrsa -out config/keys/private_key.pem 2048
   openssl rsa -in config/keys/private_key.pem -pubout -out config/keys/public_key.pem
   exit
   ```

5. **Deploy:**
   ```bash
   git push heroku main
   heroku run rails db:migrate
   ```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open source and available under the [MIT License](LICENSE).

## Contact

Your Name - your.email@example.com

Project Link: [https://github.com/yourusername/blog_app](https://github.com/yourusername/blog_app)

## Acknowledgments

- Ruby on Rails documentation
- JWT.io for JWT specification
- OpenSSL for RSA key generation
- BCrypt for password hashing