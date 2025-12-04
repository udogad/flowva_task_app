# Flowva Tasks App — Demo Script (90 seconds)

**_Use this script while recording your screen demo_**

---

## Setup (Before Recording)

1. Ensure app is installed and running: `flutter run --dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<key>`
2. Have a test email and password ready
3. Open screen recorder (or use built-in OS tool)
4. Start recording

---

## Demo Flow (90 seconds)

### Slide 1: Welcome Screen [0–10 seconds]

**Narrate:**
> "This is Flowva Tasks—a modern Flutter app for managing your to-do list in real-time. Let me walk you through the key features."

**Show:**
- Pan across the login page
- Point to the email and password fields, "Sign Up" link, and password reset option

---

### Slide 2: Sign Up [10–20 seconds]

**Narrate:**
> "First, let's create an account. I'll tap Sign Up, enter an email and password, and create a new user."

**Actions:**
1. Tap **"Sign Up"** button
2. Enter test email: `demo@example.com`
3. Enter password: `Demo123!`
4. Tap **"Create Account"**

**Show:** Brief loading spinner → redirect to Tasks screen

---

### Slide 3: Empty Tasks List [20–30 seconds]

**Narrate:**
> "Great! I'm now logged in. The app shows an empty task list with a helpful prompt to create my first task. Notice the floating action button—I'll use that to add a new task."

**Show:**
- Tap the **+** floating action button
- Show the icon and welcome message

---

### Slide 4: Create a Task [30–50 seconds]

**Narrate:**
> "Let's create a task. I'll type a title, add a description, and save it. The app uses optimistic UI, so you see the task instantly—even if there's network latency."

**Actions:**
1. Enter title: `Prepare presentation`
2. Enter description: `Design slides for Q4 planning meeting`
3. Tap **"Create Task"** button

**Show:** Task appears in list immediately, loading indicator briefly

---

### Slide 5: Toggle Completion [50–65 seconds]

**Narrate:**
> "Tasks can be marked complete with a single tap. Let's add another task quickly."

**Actions:**
1. Tap **+** button again
2. Title: `Review pull requests`
3. Description: `Check code review queue on GitHub`
4. Tap **"Create Task"**
5. Tap checkbox on first task to mark complete

**Show:**
- Task gets strikethrough, dimmed text
- List updates in real-time
- Second task appears

---

### Slide 6: Edit & Clean Architecture [65–80 seconds]

**Narrate:**
> "Tapping a task opens the detail page where you can edit or delete it. Behind the scenes, this app uses Clean Architecture with domain, data, and presentation layers—ensuring scalable, testable code. It's built with Riverpod for state management and Supabase for the backend."

**Actions:**
1. Tap on second task `Review pull requests`
2. Show the edit page with title and description fields
3. Tap back without saving
4. Show task tile again

**Show:**
- Clean, intuitive edit UI
- Back navigation works smoothly

---

### Slide 7: Profile & Offline Support [80–90 seconds]

**Narrate:**
> "Finally, let's check the profile page. The app also features offline support using local caching with Hive—so tasks sync automatically when you're back online. All tasks are secured with Row-Level Security policies in Supabase, ensuring privacy."

**Actions:**
1. Tap the three-dot menu (top-right)
2. Tap **"Profile"**
3. Show email and member since date
4. Tap back

**Show:**
- Clean profile UI
- User email and membership info

---

## Closing [90 seconds]

**Narrate:**
> "That's Flowva Tasks in action. It demonstrates modern Flutter development with Clean Architecture, Riverpod state management, Supabase integration, real-time sync, offline caching, and secure authentication. The codebase is fully tested, well-documented, and ready for production. Thanks for watching!"

**Show:**
- Do one final pan across the task list
- Briefly show the GitHub repo link (if on screen)

---

## Key Points to Emphasize

- ✅ **Clean Architecture** — scalable, testable layers
- ✅ **Real-time Sync** — Supabase Realtime subscriptions
- ✅ **Offline Support** — Hive local caching + sync queue
- ✅ **Secure Auth** — Supabase email/password + RLS policies
- ✅ **Riverpod** — reactive, efficient state management
- ✅ **Material Design** — modern, accessible UI
- ✅ **Production-Ready** — tests, CI/CD, error handling

---

## Optional Advanced Demos

If time allows or for follow-up:

1. **Show Code Quality**: Open VS Code → flutter analyze, flutter test
2. **Show RLS**: Open Supabase dashboard → show row-level security policies
3. **Show Offline**: Disable network → add task → re-enable → watch sync
4. **Show CI/CD**: Show GitHub Actions workflow passing
5. **Show Test Coverage**: `flutter test --coverage` → HTML report

---

**Good luck with your demo! 🚀**
