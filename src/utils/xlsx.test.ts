import test from 'node:test';
import assert from 'node:assert/strict';
import { crc32, exportExpensesXlsx } from './xlsx';
import type { Expense, SpendingLimits } from './expenses';

test('crc32 matches standard IEEE 802.3 check vector for "123456789"', () => {
  const bytes = new TextEncoder().encode('123456789');
  assert.equal(crc32(bytes), 0xcbf43926);
});

test('exportExpensesXlsx produces valid OOXML ZIP with Expenses and Summary sheets', () => {
  const expenses: Expense[] = [
    {
      id: 'e1',
      name: 'Tea & Snacks <Office>',
      category: 'food',
      amount: 24.5,
      date: '2026-06-14',
      createdAt: 1000,
    },
    {
      id: 'e2',
      name: 'Metro Pass',
      category: 'travel',
      amount: 45,
      date: '2026-06-15',
      createdAt: 2000,
    },
  ];
  const limits: SpendingLimits = { daily: 150, weekly: 900, monthly: 3500 };

  const bytes = exportExpensesXlsx(expenses, 'AED', limits);
  assert.ok(bytes.length > 500, 'Expected non-empty .xlsx archive');

  // Local file header PK\x03\x04
  assert.equal(bytes[0], 0x50);
  assert.equal(bytes[1], 0x4b);
  assert.equal(bytes[2], 0x03);
  assert.equal(bytes[3], 0x04);

  // End of central directory PK\x05\x06 at the end (no comment)
  const eocdOffset = bytes.length - 22;
  assert.equal(bytes[eocdOffset], 0x50);
  assert.equal(bytes[eocdOffset + 1], 0x4b);
  assert.equal(bytes[eocdOffset + 2], 0x05);
  assert.equal(bytes[eocdOffset + 3], 0x06);

  // Because entries are stored uncompressed (method 0), XML payloads are directly inspectable
  const text = new TextDecoder().decode(bytes);
  assert.ok(text.includes('[Content_Types].xml'));
  assert.ok(text.includes('xl/workbook.xml'));
  assert.ok(text.includes('xl/worksheets/sheet1.xml'));
  assert.ok(text.includes('xl/worksheets/sheet2.xml'));
  assert.ok(text.includes('Tea &amp; Snacks &lt;Office&gt;'), 'XML entities must be escaped');
  assert.ok(text.includes('Metro Pass'));
  assert.ok(text.includes('69.50'), 'Summary sheet should include total spent 69.50');
  assert.ok(text.includes('Daily Limit'));
  assert.ok(text.includes('3500.00'));
});
