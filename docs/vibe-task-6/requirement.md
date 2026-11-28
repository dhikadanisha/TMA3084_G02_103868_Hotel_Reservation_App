# REQ-112: Reserve a room

The system shall let a guest search for and reserve a room only after the guest enters valid details.

**AC1**
- Given the Book your stay form is open
- When the guest taps Search with every field empty
- Then a pop-up lists errors for location, check-in date, check-out date, name, phone, age, gmail, and policy

**AC2**
- Given a phone number with fewer than 10 digits
- When the guest taps Search
- Then the message "Use 10 or 11 digits, numbers only" appears

**AC3**
- Given a name with fewer than 3 characters
- When the guest taps Search
- Then the message "Name must have at least 3 characters" appears

**AC4**
- Given a valid location, check-in date, check-out date, name, phone, age, gmail, and accepted policy
- When the guest taps Search
- Then the Choose Your Room screen opens

**AC5**
- Given the pop-up listed "Please enter your name" and the guest closed it
- When the guest types a valid name and taps Search again
- Then "Please enter your name" no longer appears