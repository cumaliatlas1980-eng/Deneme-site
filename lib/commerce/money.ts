export type Money = {
  amountMinor: number;
  currency: string;
};

export type CartLineAmount = {
  unitAmountMinor: number;
  quantity: number;
};

export type OrderTotalsInput = {
  subtotalMinor: number;
  discountMinor?: number;
  shippingMinor?: number;
  taxMinor?: number;
};

function assertMinorUnits(value: number, label: string): void {
  if (!Number.isSafeInteger(value) || value < 0) {
    throw new RangeError(`${label} must be a non-negative safe integer in minor currency units.`);
  }
}

function assertCurrency(currency: string): void {
  if (!/^[A-Z]{3}$/.test(currency)) {
    throw new TypeError("Currency must be an uppercase ISO 4217 code.");
  }
}

function toSafeNumber(value: bigint, label: string): number {
  if (value > BigInt(Number.MAX_SAFE_INTEGER)) {
    throw new RangeError(`${label} exceeds JavaScript's safe integer range.`);
  }
  return Number(value);
}

/**
 * Format an integer minor-unit amount without using floating point for
 * intermediate arithmetic. Currency precision is taken from Intl/ISO data.
 */
export function formatMoney(
  amountMinor: number,
  currency: string,
  locale = "tr-TR"
): string {
  assertMinorUnits(amountMinor, "amountMinor");
  assertCurrency(currency);

  const fractionDigits = new Intl.NumberFormat(locale, {
    style: "currency",
    currency
  }).resolvedOptions().maximumFractionDigits ?? 2;

  const divisor = 10 ** fractionDigits;
  return new Intl.NumberFormat(locale, {
    style: "currency",
    currency,
    minimumFractionDigits: fractionDigits,
    maximumFractionDigits: fractionDigits
  }).format(amountMinor / divisor);
}

/** Basis points: 1% = 100 bps, 100% = 10,000 bps. */
export function calculatePercentageDiscount(
  amountMinor: number,
  basisPoints: number
): number {
  assertMinorUnits(amountMinor, "amountMinor");
  if (!Number.isInteger(basisPoints) || basisPoints < 0 || basisPoints > 10_000) {
    throw new RangeError("basisPoints must be an integer between 0 and 10000.");
  }

  const numerator = BigInt(amountMinor) * BigInt(basisPoints);
  const rounded = (numerator + 5_000n) / 10_000n;
  return toSafeNumber(rounded, "discount");
}

export function calculateCartSubtotal(lines: CartLineAmount[]): number {
  const total = lines.reduce((sum, line, index) => {
    assertMinorUnits(line.unitAmountMinor, `lines[${index}].unitAmountMinor`);
    if (!Number.isSafeInteger(line.quantity) || line.quantity <= 0) {
      throw new RangeError(`lines[${index}].quantity must be a positive safe integer.`);
    }
    return sum + BigInt(line.unitAmountMinor) * BigInt(line.quantity);
  }, 0n);

  return toSafeNumber(total, "cart subtotal");
}

/**
 * Tax is deliberately passed in, not inferred here. Tax treatment must be
 * determined by the configured tax rules and the legal sales jurisdiction.
 */
export function calculateOrderTotals(input: OrderTotalsInput): {
  subtotalMinor: number;
  discountMinor: number;
  shippingMinor: number;
  taxMinor: number;
  totalMinor: number;
} {
  const subtotalMinor = input.subtotalMinor;
  const discountMinor = input.discountMinor ?? 0;
  const shippingMinor = input.shippingMinor ?? 0;
  const taxMinor = input.taxMinor ?? 0;

  assertMinorUnits(subtotalMinor, "subtotalMinor");
  assertMinorUnits(discountMinor, "discountMinor");
  assertMinorUnits(shippingMinor, "shippingMinor");
  assertMinorUnits(taxMinor, "taxMinor");

  if (discountMinor > subtotalMinor) {
    throw new RangeError("discountMinor cannot exceed subtotalMinor.");
  }

  const total = BigInt(subtotalMinor) - BigInt(discountMinor) +
    BigInt(shippingMinor) + BigInt(taxMinor);

  return {
    subtotalMinor,
    discountMinor,
    shippingMinor,
    taxMinor,
    totalMinor: toSafeNumber(total, "order total")
  };
}

export function isSameCurrency(left: Money, right: Money): boolean {
  assertCurrency(left.currency);
  assertCurrency(right.currency);
  return left.currency === right.currency;
}
