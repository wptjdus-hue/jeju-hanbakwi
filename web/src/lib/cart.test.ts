import { describe, expect, it } from "vitest";
import { addToCart, cartCount, cartTotal, parseCart, setQty } from "./cart";

describe("cart", () => {
  it("parseCart: 깨진 글 · 틀린 수량은 버림", () => {
    expect(parseCart(null)).toEqual({});
    expect(parseCart("{깨짐")).toEqual({});
    expect(parseCart("[1,2]")).toEqual({});
    expect(parseCart('{"a":2,"b":0,"c":1.5,"d":"3","e":100,"f":99}')).toEqual({ a: 2, f: 99 });
  });

  it("addToCart: 없으면 1, 있으면 +1, 99개가 끝", () => {
    const one = addToCart({}, "p1");
    expect(one).toEqual({ p1: 1 });
    expect(addToCart(one, "p1")).toEqual({ p1: 2 });
    expect(addToCart({ p1: 99 }, "p1")).toEqual({ p1: 99 });
  });

  it("setQty: 바꾸고, 0 이하면 뺌", () => {
    expect(setQty({ a: 1, b: 2 }, "a", 5)).toEqual({ a: 5, b: 2 });
    expect(setQty({ a: 1, b: 2 }, "a", 0)).toEqual({ b: 2 });
    expect(setQty({ a: 1 }, "a", 500)).toEqual({ a: 99 });
  });

  it("cartCount · cartTotal: 요금 모르는 것은 합계에서 빠짐", () => {
    expect(cartCount({ a: 2, b: 3 })).toBe(5);
    expect(cartTotal([{ price: 1000, qty: 2 }, { price: null, qty: 1 }, { price: 500, qty: 1 }])).toEqual({ total: 2500, unknown: 1 });
    expect(cartTotal([])).toEqual({ total: 0, unknown: 0 });
  });
});
