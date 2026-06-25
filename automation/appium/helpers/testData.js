module.exports = {
  validUser: {
    email: process.env.TEST_EMAIL || 'sqetest@gmail.com',
    password: process.env.TEST_PASSWORD || 'sqe1234',
  },
  invalidUser: {
    email: 'wrong@example.com',
    password: 'wrongpassword',
  },
  registerUser: {
    name: 'SQE Tester',
    email: `sqetest${Date.now()}@gmail.com`,
    password: 'sqe1234',
  },
  group: {
    name: 'SQE Test Group',
    description: 'Created by Appium automation',
  },
  expense: {
    title: 'Dinner',
    amount: '1500',
    description: 'Dinner expense added by automation',
  },
  chat: {
    message: 'Hello from Appium automation',
  },
};