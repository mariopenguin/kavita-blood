# Task 6a report: users

## The flaky lockout test
The test reads the clock before and after the fifth wrong password and requires the end of the lock
to fall between those two moments plus ten minutes. `blood test server/src/api/login_tests.blood`: 6/6.
