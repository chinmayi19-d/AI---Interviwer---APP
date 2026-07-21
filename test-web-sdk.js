// Test VAPI Web SDK directly
import { Vapi } from '@vapi-ai/web';

const vapi = new Vapi('c037682b-1cb3-4cb3-9781-0638ef1bc0a6');

console.log('🧪 Testing VAPI Web SDK...');

// Test 1: Basic start without variables
console.log('Test 1: Basic start without variables');
try {
  const result1 = await vapi.start('09a2dcb7-5f04-443c-80cb-85a0c5e996fa');
  console.log('✅ Basic start result:', result1);
} catch (error) {
  console.error('❌ Basic start error:', error);
}

// Test 2: Start with variables
console.log('Test 2: Start with variables');
try {
  const result2 = await vapi.start('09a2dcb7-5f04-443c-80cb-85a0c5e996fa', {
    variableValues: {
      questions: "1. Tell me about yourself\n2. What is your experience with React?",
      role: "Frontend Developer",
      level: "Senior",
      techstack: "React, TypeScript, Next.js",
      interviewType: "Technical"
    }
  });
  console.log('✅ Variables start result:', result2);
} catch (error) {
  console.error('❌ Variables start error:', error);
}
