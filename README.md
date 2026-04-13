# Task Manager (Flutter + Supabase)

A beautifully built Flutter application for Task Management (CRUD) utilizing a modern Clean/Feature-based Architecture, Riverpod for state management, and Supabase as the backend.

## Features
- **User Authentication:** Email + Password Sign Up, Login, Logout, and session persistence.
- **Task Management:** Create, Read, Update (Complete), and Delete (CRUD) tasks.
- **Real-Time Data:** Leveraging Supabase's Real-time streams to automatically sync UI updates across devices.
- **Clean Architecture:** Organized neatly into features, decoupling data access, state logic, and UI.

## Architecture

The system utilizes a **Feature-based Clean Architecture**:
```
lib/
├── core/         // Application-wide elements: Routing, Env configuration, Theme, Networking layer.
├── shared/       // Reusable UI Widgets.
├── features/
│   ├── auth/     // Everything related to Authentication (Repository, Riverpod Controller, UI).
│   ├── tasks/    // Everything related to Task management (Models, Repository, Controller, UI).
│   └── profile/  // Simple feature to show currently logged in user info.
```

## Backend Choice Reasoning
We chose **Supabase** due to its modern Postgres architecture, natively built-in `Row Level Security (RLS)`, and simple integration with Flutter for robust Real-Time streams that eliminate the need for tedious manual data refreshes. It easily meets every requirement set forth!

## Setup Instructions

1. Obtain a `SUPABASE_URL` and `SUPABASE_ANON_KEY` from your Supabase project.
2. In the root directory, open the `.env` file and insert your keys:
   ```env
   SUPABASE_URL=YOUR_URL
   SUPABASE_ANON_KEY=YOUR_KEY
   ```
3. Run the following DB SQL command on your Supabase SQL editor to create the `tasks` table and setup RLS:
   ```sql
   create table tasks (
     id uuid default gen_random_uuid() primary key,
     user_id uuid references auth.users not null,
     title text not null,
     description text,
     is_completed boolean default false,
     created_at timestamp with time zone default timezone('utc'::text, now()) not null
   );

   -- Turn on RLS
   alter table tasks enable row level security;

   -- Policy for users to SELECT their own tasks
   create policy "Users can view their own tasks" on tasks
     for select using (auth.uid() = user_id);

   -- Policy for users to INSERT their own tasks
   create policy "Users can insert their own tasks" on tasks
     for insert with check (auth.uid() = user_id);

   -- Policy for users to UPDATE their own tasks
   create policy "Users can update their own tasks" on tasks
     for update using (auth.uid() = user_id);

   -- Policy for users to DELETE their own tasks
   create policy "Users can delete their own tasks" on tasks
     for delete using (auth.uid() = user_id);
   ```
4. Run `flutter pub get` and then `flutter run` on your preferred device!
