import { test } from 'node:test';
import assert from 'node:assert/strict';
import { greeting } from '../src/app.js';

test('greets', () => {
  assert.match(greeting('env0'), /^Hello, env0/);
});
