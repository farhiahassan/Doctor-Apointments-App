require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const connectDB = require('../config/db');
const User = require('../models/User');
const Doctor = require('../models/Doctor');

const doctors = [
  {
    name: 'Dr. Aisha Rahman',
    specialization: 'Cardiologist',
    experienceYears: 9,
    description: 'Cardiology specialist focused on heart health, prevention, and long-term wellness care.',
    availableDays: ['Mon', 'Wed', 'Fri'],
    timeSlots: ['09:00 AM', '11:00 AM', '02:00 PM'],
    email: 'dr.aisha@example.com',
  },
  {
    name: 'Dr. Lee Said',
    specialization: 'Pediatrician',
    experienceYears: 11,
    description: 'Pediatrician passionate about child development, vaccinations, and family-centered care.',
    availableDays: ['Tue', 'Thu', 'Sat'],
    timeSlots: ['10:00 AM', '12:30 PM', '04:00 PM'],
    email: 'dr.lee@example.com',
  },
  {
    name: 'Dr. Omar Khalid',
    specialization: 'Dermatologist',
    experienceYears: 7,
    description: 'Dermatology expert helping patients with skin health, acne, and cosmetic concerns.',
    availableDays: ['Mon', 'Tue', 'Thu'],
    timeSlots: ['09:30 AM', '01:00 PM', '03:30 PM'],
    email: 'dr.omar@example.com',
  },
  {
    name: 'Dr. Fatima Noor',
    specialization: 'Neurologist',
    experienceYears: 12,
    description: 'Neurologist experienced in headaches, nerve disorders, and stroke recovery support.',
    availableDays: ['Wed', 'Fri'],
    timeSlots: ['10:30 AM', '01:30 PM', '05:00 PM'],
    email: 'dr.fatima@example.com',
  },
  {
    name: 'Dr. Ahmed Yusuf',
    specialization: 'Dentist',
    experienceYears: 6,
    description: 'Dental surgeon providing preventive care, cosmetic dentistry, and restorative procedures.',
    availableDays: ['Mon', 'Thu', 'Sat'],
    timeSlots: ['08:30 AM', '11:00 AM', '01:30 PM'],
    email: 'dr.ahmed@example.com',
  },
  {
    name: 'Dr. Salma Idris',
    specialization: 'Ophthalmologist',
    experienceYears: 10,
    description: 'Eye specialist with a focus on vision care, cataract screening, and ocular health.',
    availableDays: ['Tue', 'Wed', 'Fri'],
    timeSlots: ['09:00 AM', '12:00 PM', '03:00 PM'],
    email: 'dr.salma@example.com',
  },
];

async function seed() {
  await connectDB();

  for (const doc of doctors) {
    const exists = await User.findOne({ emailOrPhone: doc.email });
    if (exists) {
      continue;
    }

    const hashed = await bcrypt.hash('doctor123', 10);
    const user = await User.create({
      fullName: doc.name,
      emailOrPhone: doc.email,
      password: hashed,
      role: 'doctor',
    });

    await Doctor.create({
      userId: user._id,
      name: doc.name,
      specialization: doc.specialization,
      experienceYears: doc.experienceYears,
      description: doc.description,
      availableDays: doc.availableDays,
      timeSlots: doc.timeSlots,
    });
  }

  console.log('Seed complete.');
  await mongoose.disconnect();
}

seed().catch((err) => {
  console.error(err);
  mongoose.disconnect();
});
