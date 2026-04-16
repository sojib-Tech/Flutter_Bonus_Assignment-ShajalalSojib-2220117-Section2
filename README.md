# flutter_ui_class

Task manager app connected to Firebase Realtime Database:

`https://fbassignmentfinal-default-rtdb.asia-southeast1.firebasedatabase.app/`

## Features

- Add task
- Delete task
- Stream-based task list updates in app
- Pull-to-refresh

## Database Rules (for mobile demo)

Use this in Firebase Realtime Database Rules:

```json
{
  "rules": {
	".read": true,
	".write": true
  }
}
```

## Run

```powershell
flutter pub get
flutter run
```
