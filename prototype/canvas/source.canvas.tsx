import { useEffect, useReducer, useRef, useState, useGrokTheme, Button, Toggle } from "grok/canvas";
import type { CSSProperties, ReactNode } from "grok/canvas";

// ───────────────────────── Types ─────────────────────────
type Suit = "S" | "H" | "D" | "C";
type Rank = "A" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" | "10" | "J" | "Q" | "K";
interface Card { id: number; rank: Rank | "0"; suit: Suit | "Z"; planted?: boolean }

type Kind = "xibang" | "xidach" | "ngulinh" | "points" | "quac";
interface Eval { kind: Kind; total: number; label: string }

type SeatId = "player" | "coward" | "maniac";
type Status = "live" | "stood" | "bust" | "five";
type Phase = "bet" | "dealing" | "play" | "ai" | "raise" | "dealerRaise" | "dealer" | "reveal" | "settle" | "won" | "lost";
type SwapMode = "deck" | "between";
type HandResult = "win" | "lose" | "push" | "dealerFold" | "youFold";

interface Hand {
  id: string;
  seat: SeatId;
  idx: 0 | 1;
  cards: Card[];
  bet: number;
  stake: number;
  status: Status;
  raisedByYou: boolean;
  raisedByDealer: boolean;
  result: HandResult | null;
  delta: number;
  note: string;
}

interface SeatInfo { stood: boolean; tell: boolean; hits: number }

interface Game {
  phase: Phase;
  deck: Card[];
  discard: Card[];
  reshuffled: boolean;
  hands: Hand[];
  dealer: Card[];
  dealerBluff: boolean;
  seats: Record<"coward" | "maniac", SeatInfo>;
  chips: number;
  candles: number;
  handNo: number;
  betChoice: number;
  tricksLeft: number;
  usedTricks: string[];
  peeked: Card | null;
  swapBetsUsed: boolean;
  swapMode: SwapMode | null;
  active: number;
  raiseQueue: string[];
  revealStep: number;
  dealStep: number;
  dealTotal: number;
  unlockAll: boolean;
  log: string[];
  lastDelta: number;
  banner: string;
  uid: number;
  // House counter-tricks (Chiêu Nhà Cái)
  house: HouseSlot[];
  houseTable: number;
  seen: SeenCard | null;
  burned: Card | null;
  burnCount: number;
  betsLocked: boolean;
  houseCallout: string;
  houseSwapAnim: number;
}

type HouseTrickId = "burn" | "spy" | "swap" | "lock";
interface HouseSlot { id: HouseTrickId; used: boolean }
interface SeenCard { handId: string; cardId: number; label: string; weak: boolean }

type Action =
  | { type: "newRun" }
  | { type: "setBet"; bet: number }
  | { type: "deal" }
  | { type: "dealStep" }
  | { type: "dealDone" }
  | { type: "hit" }
  | { type: "stand" }
  | { type: "selectHand"; idx: number }
  | { type: "peek" }
  | { type: "swapMenu" }
  | { type: "swap"; mode: SwapMode }
  | { type: "cancelSwap" }
  | { type: "plant" }
  | { type: "openCua" }
  | { type: "swapBets" }
  | { type: "raise"; id: string }
  | { type: "endRaise" }
  | { type: "respond"; call: boolean }
  | { type: "aiStep" }
  | { type: "dealerStep" }
  | { type: "revealStep" }
  | { type: "nextHand" }
  | { type: "unlock"; v: boolean };

// ───────────────────────── Constants ─────────────────────────
const START_CHIPS = 50;
const REFILL = 40;
const TARGET = 150;
const TABLES = [
  { name: "Table 1", min: 5 },
  { name: "Table 2", min: 10 },
  { name: "Table 3", min: 20 },
];
const TRICKS_PER_ROUND = 2;
const SUITS: Suit[] = ["S", "H", "D", "C"];
const RANKS: Rank[] = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"];
const SUIT_GLYPH: Record<Suit | "Z", string> = { S: "♠", H: "♥", D: "♦", C: "♣", Z: "✦" };

// ───────────────────────── Deck helpers ─────────────────────────
let cardUid = 1;
function freshDeck(): Card[] {
  const d: Card[] = [];
  for (const s of SUITS) for (const r of RANKS) d.push({ id: cardUid++, rank: r, suit: s });
  return shuffle(d);
}
function shuffle<T>(a: T[]): T[] {
  const x = a.slice();
  for (let i = x.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    const t = x[i]; x[i] = x[j]; x[j] = t;
  }
  return x;
}
function isTen(c: Card): boolean { return c.rank === "10" || c.rank === "J" || c.rank === "Q" || c.rank === "K"; }
function lowVal(c: Card): number {
  if (c.rank === "0") return 0;
  if (c.rank === "A") return 1;
  if (isTen(c)) return 10;
  return Number(c.rank);
}
function isLow(c: Card): boolean { return c.rank === "0" || c.rank === "A" || (!isTen(c) && Number(c.rank) <= 6); }

function evaluate(cards: Card[]): Eval {
  const n = cards.length;
  const aces = cards.filter((c) => c.rank === "A").length;
  if (n === 2 && aces === 2) return { kind: "xibang", total: 22, label: "Xì Bàng" };
  if (n === 2 && aces === 1 && cards.some(isTen)) return { kind: "xidach", total: 21, label: "Xì Dách" };
  let base = 0;
  for (const c of cards) if (c.rank !== "A") base += lowVal(c);
  let total: number;
  if (n <= 2) {
    total = base + aces * 11;
  } else {
    // each Ace is 10 or 1: choose the highest total <= 21, otherwise the lowest
    let best = -1;
    let worst = Infinity;
    const combos = 1 << aces;
    for (let m = 0; m < combos; m++) {
      let t = base;
      for (let i = 0; i < aces; i++) t += (m >> i) & 1 ? 10 : 1;
      if (t <= 21 && t > best) best = t;
      if (t < worst) worst = t;
    }
    total = best >= 0 ? best : worst;
  }
  if (total > 21) return { kind: "quac", total, label: "Quắc " + total };
  if (n >= 5) return { kind: "ngulinh", total, label: "Ngũ Linh " + total };
  return { kind: "points", total, label: String(total) };
}

const KIND_RANK: Record<Kind, number> = { xibang: 5, xidach: 4, ngulinh: 3, points: 2, quac: 1 };
function compare(a: Eval, b: Eval): number {
  if (KIND_RANK[a.kind] !== KIND_RANK[b.kind]) return KIND_RANK[a.kind] - KIND_RANK[b.kind];
  if (a.kind === "quac" || a.kind === "xibang" || a.kind === "xidach") return 0;
  if (a.kind === "ngulinh") return b.total - a.total; // lower 5-card total wins
  return a.total - b.total;
}

// ───────────────────────── Game helpers ─────────────────────────
function tableIndex(chips: number): number {
  if (chips >= 100) return 2;
  if (chips >= 70) return 1;
  return 0;
}
function minBet(chips: number): number { return TABLES[tableIndex(chips)].min; }

function logPush(g: Game, line: string): void {
  g.log = [line, ...g.log].slice(0, 40);
}

function draw(g: Game): Card {
  if (g.deck.length === 0) {
    g.deck = shuffle(g.discard.filter((c) => !c.planted));
    g.discard = [];
    if (g.deck.length === 0) g.deck = freshDeck();
    logPush(g, "Shoe ran out — reshuffled.");
  }
  const c = g.deck.pop() as Card;
  g.peeked = null;
  return c;
}

function playerHands(g: Game): Hand[] { return g.hands.filter((h) => h.seat === "player"); }
function handName(h: Hand): string {
  if (h.seat === "player") return h.idx === 0 ? "You" : "Your Cửa 2";
  return h.seat === "coward" ? "Coward" : "Maniac";
}

function clone(g: Game): Game {
  return {
    ...g,
    deck: g.deck.slice(),
    discard: g.discard.slice(),
    hands: g.hands.map((h) => ({ ...h, cards: h.cards.slice() })),
    dealer: g.dealer.slice(),
    seats: { coward: { ...g.seats.coward }, maniac: { ...g.seats.maniac } },
    usedTricks: g.usedTricks.slice(),
    raiseQueue: g.raiseQueue.slice(),
    log: g.log.slice(),
    house: g.house.map((x) => ({ ...x })),
  };
}

function initialGame(): Game {
  return {
    phase: "bet",
    deck: freshDeck(),
    discard: [],
    reshuffled: false,
    hands: [],
    dealer: [],
    dealerBluff: false,
    seats: { coward: { stood: false, tell: false, hits: 0 }, maniac: { stood: false, tell: false, hits: 0 } },
    chips: START_CHIPS,
    candles: 3,
    handNo: 1,
    betChoice: 5,
    tricksLeft: TRICKS_PER_ROUND,
    usedTricks: [],
    peeked: null,
    swapBetsUsed: false,
    swapMode: null,
    active: 0,
    raiseQueue: [],
    revealStep: 0,
    dealStep: 0,
    dealTotal: 8,
    unlockAll: false,
    log: ["Welcome to the table. Reach " + TARGET + " chips before your 3 candles burn out."],
    lastDelta: 0,
    banner: "",
    uid: 0,
    house: [],
    houseTable: 0,
    seen: null,
    burned: null,
    burnCount: 0,
    betsLocked: false,
    houseCallout: "",
    houseSwapAnim: 0,
  };
}

function tricksUnlocked(g: Game): boolean { return g.unlockAll || g.handNo >= 2; }

// Status after a card lands
function refreshStatus(h: Hand): void {
  if (h.status === "stood") return;
  const e = evaluate(h.cards);
  if (e.kind === "quac") h.status = "live";
  else if (h.cards.length >= 5) h.status = "five";
  else if (e.kind === "xibang" || e.kind === "xidach") h.status = "stood";
  else if (h.status === "bust") h.status = "live"; // a swap can rescue a bust
}

function nextPlayerHand(g: Game): void {
  const ph = playerHands(g);
  const open = ph.findIndex((h) => h.status === "live");
  if (open >= 0) { g.active = open; return; }
  g.phase = "ai";
}

function startRaisePhase(g: Game): void {
  g.phase = "raise";
  tryLock(g);
  g.active = 0;
  logPush(g, "All seats are set. Raise (Tố) the dealer or go to the Xét.");
}

// ───────────────────────── AI ─────────────────────────
function aiDecide(g: Game, seat: "coward" | "maniac"): "hit" | "stand" {
  const h = g.hands.find((x) => x.seat === seat);
  if (!h) return "stand";
  const e = evaluate(h.cards);
  if (h.cards.length >= 5 || e.kind === "quac" || e.kind === "xibang" || e.kind === "xidach") return "stand";
  if (e.total < 16) return "hit";
  if (seat === "coward") return "stand"; // stands at 16–17+
  // Maniac chases Ngũ Linh with 3+ low cards while the total is safe
  const lows = h.cards.filter(isLow).length;
  if (h.cards.length >= 3 && lows >= 3 && e.total <= 18) return "hit";
  if (e.total <= 16) return "hit";
  return "stand";
}

function aiTell(g: Game, seat: "coward" | "maniac"): boolean {
  const h = g.hands.find((x) => x.seat === seat);
  if (!h) return false;
  const e = evaluate(h.cards);
  if (seat === "coward") {
    // nervous when weak or busted — readable, but not perfect
    const nervous = e.kind === "quac" || (e.kind === "points" && e.total <= 17);
    return nervous ? Math.random() < 0.85 : Math.random() < 0.12;
  }
  // Maniac grins when chasing or holding a big hand
  const lows = h.cards.filter(isLow).length;
  const excited = e.kind === "ngulinh" || (lows >= 3 && h.cards.length >= 3);
  return excited ? Math.random() < 0.8 : Math.random() < 0.2;
}

function finishSeat(g: Game, seat: "coward" | "maniac"): void {
  const h = g.hands.find((x) => x.seat === seat);
  const info = g.seats[seat];
  info.stood = true;
  info.tell = aiTell(g, seat);
  if (h) {
    const e = evaluate(h.cards);
    h.status = e.kind === "quac" ? "bust" : h.cards.length >= 5 ? "five" : "stood";
  }
  const name = seat === "coward" ? "Coward" : "Maniac";
  const tell = seat === "coward"
    ? (info.tell ? " — hesitates, fingers tapping the table…" : " — calm, leans back.")
    : (info.tell ? " — grinning wide." : " — shrugs.");
  logPush(g, name + " stands on " + (h ? h.cards.length : 0) + " cards" + tell);
}

function runAiStep(g: Game): void {
  for (const seat of ["coward", "maniac"] as const) {
    if (g.seats[seat].stood) continue;
    const h = g.hands.find((x) => x.seat === seat);
    if (!h) { g.seats[seat].stood = true; continue; }
    const d = aiDecide(g, seat);
    if (d === "hit") {
      h.cards.push(draw(g));
      g.seats[seat].hits += 1;
      logPush(g, (seat === "coward" ? "Coward" : "Maniac") + " hits (" + h.cards.length + " cards).");
      if (h.cards.length >= 5 || evaluate(h.cards).kind === "quac") {
        // busted seats sit poker-faced; 5-card hands stop
        if (Math.random() < 0.5 || h.cards.length >= 5) finishSeat(g, seat);
      }
      return;
    }
    finishSeat(g, seat);
    return;
  }
  startRaisePhase(g);
}

// Dealer decision on your Raise
function dealerAnswersRaise(g: Game, h: Hand): "call" | "fold" {
  const d = evaluate(g.dealer);
  let p: number;
  if (d.kind === "xibang" || d.kind === "xidach" || d.kind === "ngulinh") p = 1;
  else if (d.kind === "quac") p = 0.1;
  else if (d.total >= 19) p = 0.9;
  else if (d.total >= 17) p = 0.6;
  else p = 0.3;
  // reads your table: a 4–5 card hand looks like a Ngũ Linh chase
  if (h.cards.length >= 4) p -= 0.1;
  // House Spy: if the dealer saw a card in this hand, it calls quắc bluffs smarter
  if (g.seen && g.seen.handId === h.id) {
    const stillThere = h.cards.some((c) => c.id === g.seen?.cardId);
    if (stillThere) {
      const e = evaluate(h.cards);
      if (e.kind === "quac" && g.seen.weak === false) p += 0.45; // saw a big card in a busted-looking hand
      if (g.seen.weak) p += 0.25; // saw a weak card: less afraid
      else p -= 0.15;
    }
  }
  return Math.random() < Math.max(0.05, Math.min(1, p)) ? "call" : "fold";
}
function seenBoost(g: Game, t: Hand): number {
  if (!g.seen || g.seen.handId !== t.id) return 0;
  if (!t.cards.some((c) => c.id === g.seen?.cardId)) return 0;
  return g.seen.weak ? 0.35 : -0.1;
}

function maybeDealerRaise(g: Game): void {
  const targets = playerHands(g).filter((h) => !h.raisedByYou && h.result === null);
  if (targets.length === 0) { g.phase = "dealer"; return; }
  const d = evaluate(g.dealer);
  let p = 0;
  if (d.kind === "xibang" || d.kind === "xidach" || d.total >= 19) p = 0.45;
  else if (d.kind === "quac" && Math.random() < 0.5) { p = 1; g.dealerBluff = true; }
  else if (d.total <= 17) p = 0.08;
  // House Spy: prefer to raise the hand where it saw a weak card
  const sorted = targets.slice().sort((a, b) => seenBoost(g, b) - seenBoost(g, a));
  const t = seenBoost(g, sorted[0]) !== 0 ? sorted[0] : targets[Math.floor(Math.random() * targets.length)];
  p += seenBoost(g, t);
  if (Math.random() >= Math.min(0.95, p)) { g.phase = "dealer"; return; }
  if (g.chips < t.bet) { g.phase = "dealer"; return; } // you couldn't cover a call
  t.raisedByDealer = true;
  g.raiseQueue = [t.id];
  g.phase = "dealerRaise";
  logPush(g, "Nhà Cái slides chips forward — Tố! on " + handName(t) + ". Call for double or fold for half.");
}

function runDealerStep(g: Game): void {
  if (tryHouseSwap(g)) return;
  const d = evaluate(g.dealer);
  const mustHit = d.kind !== "quac" && d.kind !== "xibang" && d.kind !== "xidach" && g.dealer.length < 5 && d.total < 16;
  // When you raised and the House called, the dealer feels pressure to chase a higher score on 16–17 (and sometimes 18 vs a 2-card raise)
  const raisedHands = playerHands(g).filter((h) => h.raisedByYou && h.result === null);
  const spySawWeak = !!g.seen && g.seen.weak && raisedHands.some((h) => h.id === g.seen?.handId && h.cards.some((c) => c.id === g.seen?.cardId));
  let pressured = false;
  if (raisedHands.length > 0 && d.kind === "points" && g.dealer.length < 5 && !spySawWeak) {
    const twoCardRaise = raisedHands.some((h) => h.cards.length === 2);
    const p = d.total === 16 ? 0.8 : d.total === 17 ? 0.55 : d.total === 18 && twoCardRaise ? 0.2 : 0;
    pressured = p > 0 && Math.random() < p;
  }
  // Dealer with 16 sometimes pushes for more on later tables even without a raise
  const greedy = !pressured && d.kind === "points" && d.total === 16 && g.dealer.length < 5 && tableIndex(g.chips) >= 1 && Math.random() < 0.35;
  if (mustHit || pressured || greedy) {
    g.dealer.push(draw(g));
    if (!mustHit && pressured) logPush(g, "Nhà Cái feels the Tố pressure and draws again (" + g.dealer.length + " cards)!");
    else logPush(g, "Nhà Cái draws (" + g.dealer.length + " cards).");
    return;
  }
  g.phase = "reveal";
  g.revealStep = 0;
  const strong = d.kind === "xibang" || d.kind === "xidach" || (d.kind !== "quac" && d.total >= 19);
  if (strong) logPush(g, "Xét! Nhà Cái flips early — confident.");
  else if (d.kind === "quac" || d.total <= 17) logPush(g, Math.random() < 0.3 ? "Xét! Nhà Cái flips early — a bluff?" : "Xét! Cards on the table.");
  else logPush(g, "Xét! Cards on the table.");
}

// ───────────────────────── Settlement ─────────────────────────
function settleHand(h: Hand, dealerEval: Eval): void {
  if (h.result === "dealerFold" || h.result === "youFold") return;
  const e = evaluate(h.cards);
  const c = compare(e, dealerEval);
  if (c > 0) {
    h.result = "win";
    let mult = 1;
    if (e.kind === "xibang") mult = 2;
    else if (e.kind === "xidach" || e.kind === "ngulinh") mult = 1.5;
    h.delta = Math.round(h.stake * mult);
    h.note = e.kind === "quac" ? "Dealer bust too? No — you win" : "";
  } else if (c < 0) {
    h.result = "lose";
    h.delta = -h.stake;
  } else {
    h.result = "push";
    h.delta = 0;
  }
  if (h.result === "push" && e.kind === "quac") h.note = "Both quắc — push";
}

function settleRound(g: Game): void {
  const dealerEval = evaluate(g.dealer);
  let delta = 0;
  for (const h of g.hands) {
    if (h.seat === "player" && (h.result === "dealerFold" || h.result === "youFold")) {
      // already settled when someone folded
    } else if (h.seat === "player") {
      settleHand(h, dealerEval);
      g.chips += h.stake + h.delta;
      delta += h.delta;
    } else {
      const c = compare(evaluate(h.cards), dealerEval);
      h.result = c > 0 ? "win" : c < 0 ? "lose" : "push";
      h.delta = c > 0 ? h.stake : c < 0 ? -h.stake : 0;
    }
  }
  // chips already credited for folds; count them in round delta
  for (const h of playerHands(g)) if (h.result === "dealerFold" || h.result === "youFold") delta += h.delta;
  g.lastDelta = delta;
  for (const h of g.hands) g.discard.push(...h.cards);
  g.discard.push(...g.dealer);

  const summary = playerHands(g).map((h) => handName(h) + ": " + resultText(h)).join(" · ");
  logPush(g, "Round " + g.handNo + " — " + summary + " (" + (delta >= 0 ? "+" : "") + delta + ")");

  if (g.chips >= TARGET) {
    g.phase = "won";
    g.banner = "Debt paid! You walked out with " + g.chips + " chips.";
    return;
  }
  const mb = minBet(g.chips);
  if (g.chips < mb) {
    g.candles -= 1;
    if (g.candles <= 0) {
      g.phase = "lost";
      g.banner = "The last candle went out. The house keeps the table.";
      return;
    }
    g.chips = REFILL;
    logPush(g, "Broke — a candle burns out. Stack refilled to " + REFILL + ".");
  }
  g.phase = "settle";
}

function resultText(h: Hand): string {
  switch (h.result) {
    case "win": return "WIN +" + h.delta;
    case "lose": return "LOSE " + h.delta;
    case "push": return "PUSH";
    case "dealerFold": return "DEALER FOLDED +" + h.delta;
    case "youFold": return "YOU FOLDED " + h.delta;
    default: return "";
  }
}

// ───────────────────────── House counter-tricks ─────────────────────────
const HOUSE_INFO: Record<HouseTrickId, { name: string; vi: string; desc: string }> = {
  burn: { name: "Burn Top", vi: "Đốt Bài", desc: "Burns the top card after your Peek or Plant 0" },
  spy: { name: "House Spy", vi: "Soi 1 Lá", desc: "Peeks at one of your cards (tagged Seen)" },
  swap: { name: "House Swap", vi: "Tráo Nọc", desc: "Swaps its last card with the shoe when weak or quắc" },
  lock: { name: "Lock-In", vi: "Khóa Cửa", desc: "Locks both bets so Swap Bets is disabled" },
};

function pickHouseTricks(table: number): HouseSlot[] {
  const pool: HouseTrickId[] = table === 0 ? ["burn", "spy", "swap"] : ["burn", "spy", "swap", "lock"];
  const shuffled = shuffle(pool);
  return shuffled.slice(0, table === 0 ? 1 : 2).map((id) => ({ id, used: false }));
}

function houseReady(g: Game, id: HouseTrickId): HouseSlot | undefined {
  return g.house.find((x) => x.id === id && !x.used);
}

function houseAnnounce(g: Game, slot: HouseSlot, line: string): void {
  slot.used = true;
  g.houseCallout = "Nhà Cái: " + HOUSE_INFO[slot.id].name + " (" + HOUSE_INFO[slot.id].vi + ")! " + line;
  logPush(g, "⚑ Chiêu Nhà Cái — " + HOUSE_INFO[slot.id].name + " · " + HOUSE_INFO[slot.id].vi + ": " + line);
}

function cardText(c: Card): string {
  return c.rank === "0" ? "0" : c.rank + SUIT_GLYPH[c.suit];
}

// Burn Top: reacts to Peek / Plant 0
function tryBurn(g: Game, trigger: "peek" | "plant"): void {
  const slot = houseReady(g, "burn");
  if (!slot || g.deck.length === 0) return;
  const top = g.deck[g.deck.length - 1];
  const tempting = top.rank === "0" || top.rank === "A" || (!isTen(top) && Number(top.rank) <= 6);
  const fires = trigger === "plant" || tempting ? true : Math.random() < 0.75;
  if (!fires) return;
  g.deck.pop();
  g.discard.push(top);
  g.burned = top;
  g.burnCount += 1;
  g.peeked = null;
  houseAnnounce(g, slot, "Burned the top card " + cardText(top) + (trigger === "plant" ? " — your planted card is gone." : " — your peek is cleared."));
}

// House Spy: sees one of your cards
function trySpy(g: Game, h: Hand | undefined): void {
  const slot = houseReady(g, "spy");
  if (!slot || !h || h.seat !== "player" || h.cards.length === 0) return;
  const c = h.cards[Math.floor(Math.random() * h.cards.length)];
  const weak = c.rank === "0" || (!isTen(c) && c.rank !== "A" && Number(c.rank) <= 6);
  g.seen = { handId: h.id, cardId: c.id, label: cardText(c), weak };
  houseAnnounce(g, slot, "Peeked at your " + cardText(c) + " in " + (h.idx === 0 ? "Cửa 1" : "Cửa 2") + " — it's tagged Seen.");
}

// Lock-In: locks bets if 2nd cửa is open and Swap Bets unused
function tryLock(g: Game): void {
  const slot = houseReady(g, "lock");
  if (!slot || playerHands(g).length < 2 || g.swapBetsUsed || g.betsLocked) return;
  g.betsLocked = true;
  houseAnnounce(g, slot, "Both bets are locked — Swap Bets (Đổi Cược) is disabled this round.");
}

// House Swap: dealer swaps its last card with the top of the shoe
function tryHouseSwap(g: Game): boolean {
  const slot = houseReady(g, "swap");
  if (!slot || g.dealer.length === 0 || g.deck.length === 0) return false;
  const d = evaluate(g.dealer);
  const weak = d.kind === "quac" || (d.kind === "points" && d.total >= 15 && d.total <= 17);
  if (!weak) return false;
  const last = g.dealer[g.dealer.length - 1];
  const top = g.deck[g.deck.length - 1];
  g.dealer[g.dealer.length - 1] = top;
  g.deck[g.deck.length - 1] = last;
  g.houseSwapAnim += 1;
  const after = evaluate(g.dealer);
  houseAnnounce(g, slot, "Nhà Cái swapped a card! (" + (d.kind === "quac" ? "was quắc" : "was sitting on " + d.total) + (after.kind === "quac" ? ", still shaky" : "") + ")");
  return true;
}

// ───────────────────────── Dealing ─────────────────────────
const DEAL_STEP_MS = 130;
type DealTarget = "coward" | "player" | "maniac" | "dealer";
const DEAL_ORDER: DealTarget[] = ["coward", "player", "maniac", "dealer"];

// Where the n-th dealt card (0-based) goes: Coward → You → Maniac → Nhà Cái, twice around.
function dealTargetAt(n: number): DealTarget { return DEAL_ORDER[n % 4]; }

function dealOneCard(g: Game): void {
  const target = dealTargetAt(g.dealStep);
  const c = draw(g);
  if (target === "dealer") g.dealer.push(c);
  else {
    const h = g.hands.find((x) => x.seat === target);
    if (h) h.cards.push(c);
  }
  g.dealStep += 1;
}

function finishDealing(g: Game): void {
  // safety: if anything is missing, complete the deal instantly
  let guard = 0;
  while (g.dealStep < g.dealTotal && guard++ < 16) dealOneCard(g);
  for (const h of g.hands) {
    const e = evaluate(h.cards);
    if (e.kind === "xibang" || e.kind === "xidach") h.status = "stood";
  }
  logPush(g, "Round " + g.handNo + " — cards dealt.");
  if (g.house.length > 0) logPush(g, "Nhà Cái's counter-tricks this round: " + g.house.map((x) => HOUSE_INFO[x.id].name + " (" + HOUSE_INFO[x.id].vi + ")").join(" + "));
  const pe = evaluate(playerHands(g)[0].cards);
  if (pe.kind === "xibang" || pe.kind === "xidach") logPush(g, "You hold " + pe.label + "!");
  g.phase = "play";
  nextPlayerHand(g);
}

// ───────────────────────── Reducer ─────────────────────────
function reducer(prev: Game, a: Action): Game {
  if (a.type === "newRun") {
    const n = initialGame();
    n.unlockAll = prev.unlockAll;
    n.uid = prev.uid + 1;
    return n;
  }
  if (a.type === "unlock") return { ...prev, unlockAll: a.v };
  const g = clone(prev);

  switch (a.type) {
    case "setBet": {
      if (g.phase !== "bet") return prev;
      const mb = minBet(g.chips);
      g.betChoice = Math.max(mb, Math.min(a.bet, g.chips));
      return g;
    }
    case "deal": {
      if (g.phase !== "bet") return prev;
      if (g.deck.length < 18) {
        g.deck = freshDeck();
        g.discard = [];
        g.reshuffled = true;
        logPush(g, "Shoe reshuffled.");
      } else g.reshuffled = false;
      const mb = minBet(g.chips);
      const bet = Math.max(mb, Math.min(g.betChoice, g.chips));
      g.betChoice = bet;
      g.hands = [];
      g.dealer = [];
      g.seats = { coward: { stood: false, tell: false, hits: 0 }, maniac: { stood: false, tell: false, hits: 0 } };
      g.tricksLeft = TRICKS_PER_ROUND;
      g.usedTricks = [];
      g.peeked = null;
      g.swapBetsUsed = false;
      g.swapMode = null;
      g.active = 0;
      g.raiseQueue = [];
      g.revealStep = 0;
      g.dealerBluff = false;
      g.lastDelta = 0;
      const mk = (seat: SeatId, idx: 0 | 1, b: number): Hand => ({
        id: seat + idx, seat, idx, cards: [], bet: b, stake: b, status: "live",
        raisedByYou: false, raisedByDealer: false, result: null, delta: 0, note: "",
      });
      const aiBet = mb;
      g.hands.push(mk("player", 0, bet), mk("coward", 0, aiBet), mk("maniac", 0, aiBet));
      g.chips -= bet;
      g.dealStep = 0;
      g.dealTotal = 8;
      g.houseTable = tableIndex(g.chips + bet);
      g.house = pickHouseTricks(g.houseTable);
      g.seen = null;
      g.burned = null;
      g.betsLocked = false;
      g.houseCallout = "";
      logPush(g, "Round " + g.handNo + " — bet " + bet + ". Dealing…");
      g.phase = "dealing";
      dealOneCard(g);
      return g;
    }
    case "dealStep": {
      if (g.phase !== "dealing") return prev;
      if (g.dealStep < g.dealTotal) dealOneCard(g);
      if (g.dealStep >= g.dealTotal) finishDealing(g);
      return g;
    }
    case "dealDone": {
      if (g.phase !== "dealing") return prev;
      finishDealing(g);
      return g;
    }
    case "selectHand": {
      if (g.phase !== "play") return prev;
      const ph = playerHands(g);
      if (a.idx >= 0 && a.idx < ph.length && ph[a.idx].status === "live") g.active = a.idx;
      return g;
    }
    case "hit": {
      if (g.phase !== "play") return prev;
      const h = playerHands(g)[g.active];
      if (!h || h.status !== "live" || h.cards.length >= 5) return prev;
      h.cards.push(draw(g));
      refreshStatus(h);
      const e = evaluate(h.cards);
      logPush(g, handName(h) + " hits → " + h.cards.length + " cards.");
      if (e.kind === "quac") logPush(g, handName(h) + " is over 21. Poker face — nobody knows until the Xét.");
      if (h.cards.length >= 3 && Math.random() < 0.4) trySpy(g, h);
      if (h.status !== "live" && h.status !== "bust") nextPlayerHand(g);
      return g;
    }
    case "stand": {
      if (g.phase !== "play") return prev;
      const h = playerHands(g)[g.active];
      if (!h || h.status !== "live") return prev;
      const e = evaluate(h.cards);
      if (e.kind !== "quac" && e.total < 16) return prev;
      h.status = e.kind === "quac" ? "bust" : "stood";
      logPush(g, handName(h) + " stands.");
      trySpy(g, h);
      if (h.idx === 0) tryLock(g);
      nextPlayerHand(g);
      return g;
    }
    case "peek": {
      if (g.phase !== "play" || g.tricksLeft <= 0 || g.deck.length === 0) return prev;
      g.peeked = g.deck[g.deck.length - 1];
      g.tricksLeft -= 1;
      g.usedTricks.push("peek");
      logPush(g, "Soi Nọc — you glimpse the top card.");
      tryBurn(g, "peek");
      return g;
    }
    case "swapMenu": {
      if (g.phase !== "play" || g.tricksLeft <= 0) return prev;
      if (playerHands(g).length > 1) { g.swapMode = g.swapMode ? null : "deck"; return g; }
      return reducer(prev, { type: "swap", mode: "deck" });
    }
    case "cancelSwap": { g.swapMode = null; return g; }
    case "swap": {
      if (g.phase !== "play" || g.tricksLeft <= 0) return prev;
      const ph = playerHands(g);
      const h = ph[g.active];
      if (!h || h.cards.length === 0) return prev;
      if (a.mode === "deck") {
        if (g.deck.length === 0) return prev;
        const top = g.deck[g.deck.length - 1];
        const last = h.cards[h.cards.length - 1];
        g.deck[g.deck.length - 1] = last;
        h.cards[h.cards.length - 1] = top;
        g.peeked = null;
        logPush(g, "Tráo Bài — " + handName(h) + " swaps the last card with the top of the deck.");
      } else {
        if (ph.length < 2) return prev;
        const other = ph[g.active === 0 ? 1 : 0];
        const i1 = h.cards.length - 1;
        const i2 = other.cards.length - 1;
        const t = h.cards[i1];
        h.cards[i1] = other.cards[i2];
        other.cards[i2] = t;
        logPush(g, "Tráo Bài — swapped last cards between Cửa 1 and Cửa 2.");
      }
      for (const x of ph) {
        if (x.status === "bust" || x.status === "five" || x.status === "live") x.status = "live";
        refreshStatus(x);
      }
      g.tricksLeft -= 1;
      g.usedTricks.push("swap");
      g.swapMode = null;
      // if a swap finished the active hand (natural/five), advance
      const act = ph[g.active];
      if (act && act.status !== "live" && act.status !== "bust") nextPlayerHand(g);
      else if (ph.every((x) => x.status !== "live")) nextPlayerHand(g);
      return g;
    }
    case "plant": {
      if (g.phase !== "play" || g.tricksLeft <= 0 || !tricksUnlocked(g)) return prev;
      g.deck.push({ id: cardUid++, rank: "0", suit: "Z", planted: true });
      g.peeked = null;
      g.tricksLeft -= 1;
      g.usedTricks.push("plant");
      logPush(g, "Cài Lá 0 — a visible 0 sits on top of the deck.");
      tryBurn(g, "plant");
      return g;
    }
    case "openCua": {
      if (g.phase !== "play" || g.tricksLeft <= 0 || !tricksUnlocked(g)) return prev;
      const ph = playerHands(g);
      if (ph.length > 1) return prev;
      const bet2 = Math.min(ph[0].bet, g.chips);
      if (bet2 < 1) return prev;
      g.chips -= bet2;
      const h2: Hand = { id: "player1", seat: "player", idx: 1, cards: [], bet: bet2, stake: bet2, status: "live",
        raisedByYou: false, raisedByDealer: false, result: null, delta: 0, note: "" };
      h2.cards.push(draw(g), draw(g));
      refreshStatus(h2);
      const e = evaluate(h2.cards);
      if (e.kind === "xibang" || e.kind === "xidach") h2.status = "stood";
      // insert after first player hand to keep order
      const at = g.hands.findIndex((x) => x.seat === "player");
      g.hands.splice(at + 1, 0, h2);
      g.tricksLeft -= 1;
      g.usedTricks.push("open");
      logPush(g, "Mở Cửa Phụ — second cửa opened with " + bet2 + " chips.");
      if (playerHands(g)[g.active].status !== "live") nextPlayerHand(g);
      return g;
    }
    case "swapBets": {
      if (g.phase !== "play" && g.phase !== "raise" && g.phase !== "ai") return prev;
      const ph = playerHands(g);
      if (ph.length < 2 || g.swapBetsUsed || g.betsLocked) return prev;
      const t = ph[0].bet;
      ph[0].bet = ph[1].bet; ph[0].stake = ph[1].bet;
      ph[1].bet = t; ph[1].stake = t;
      g.swapBetsUsed = true;
      logPush(g, "Đổi Cược — bets swapped: Cửa 1 = " + ph[0].bet + ", Cửa 2 = " + ph[1].bet + ".");
      return g;
    }
    case "raise": {
      if (g.phase !== "raise") return prev;
      const h = playerHands(g).find((x) => x.id === a.id && !x.raisedByYou && x.result === null);
      if (!h || g.chips < h.bet) return prev;
      h.raisedByYou = true;
      g.chips -= h.bet;
      h.stake = h.bet * 2;
      const ans = dealerAnswersRaise(g, h);
      if (ans === "fold") {
        h.result = "dealerFold";
        h.delta = Math.round(h.bet * 0.5);
        g.chips += h.stake + h.delta;
        logPush(g, "Tố on " + handName(h) + " — Nhà Cái FOLDS and pays " + h.delta + " without flipping.");
      } else {
        logPush(g, "Tố on " + handName(h) + " — Nhà Cái CALLS. Stake is now " + h.stake + ".");
      }
      if (!playerHands(g).some((x) => !x.raisedByYou && x.result === null)) {
        // no more raises possible; stay so player can press Xét
      }
      return g;
    }
    case "endRaise": {
      if (g.phase !== "raise") return prev;
      maybeDealerRaise(g);
      return g;
    }
    case "respond": {
      if (g.phase !== "dealerRaise") return prev;
      const id = g.raiseQueue[0];
      const h = g.hands.find((x) => x.id === id);
      if (!h) { g.phase = "dealer"; return g; }
      if (a.call) {
        if (g.chips < h.bet) return prev;
        g.chips -= h.bet;
        h.stake = h.bet * 2;
        logPush(g, "You call. Stake on " + handName(h) + " is now " + h.stake + ".");
      } else {
        h.result = "youFold";
        const lost = Math.floor(h.bet * 0.5);
        h.delta = -lost;
        g.chips += h.bet - lost;
        logPush(g, "You fold " + handName(h) + " and give up " + lost + ".");
      }
      g.raiseQueue = [];
      g.phase = "dealer";
      return g;
    }
    case "aiStep": {
      if (g.phase !== "ai") return prev;
      runAiStep(g);
      return g;
    }
    case "dealerStep": {
      if (g.phase !== "dealer") return prev;
      runDealerStep(g);
      return g;
    }
    case "revealStep": {
      if (g.phase !== "reveal") return prev;
      const steps = g.hands.length + 1;
      g.revealStep += 1;
      if (g.revealStep >= steps) settleRound(g);
      return g;
    }
    case "nextHand": {
      if (g.phase !== "settle") return prev;
      g.handNo += 1;
      g.phase = "bet";
      const mb = minBet(g.chips);
      g.betChoice = Math.max(mb, Math.min(g.betChoice, g.chips));
      g.hands = [];
      g.dealer = [];
      g.peeked = null;
      return g;
    }
    default:
      return prev;
  }
}

// ───────────────────────── UI ─────────────────────────
type CardAnim = "deal" | "dealFlip" | "draw" | "drawFlip";
const ANIM_CLASS: Record<CardAnim, string> = { deal: "xd-deal", dealFlip: "xd-deal-flip", draw: "xd-draw", drawFlip: "xd-draw-flip" };

function PlayingCard({ card, faceDown, small, highlight, anim, from, seen }: { card?: Card; faceDown?: boolean; small?: boolean; highlight?: boolean; anim?: CardAnim; from?: DealTarget | "shoe"; seen?: boolean }) {
  const wrap = anim ? ANIM_CLASS[anim] + (from ? " xd-from-" + from : "") : undefined;
  const t = useGrokTheme();
  const w = small ? 40 : 56;
  const h = small ? 58 : 80;
  const base: CSSProperties = {
    width: w, height: h, borderRadius: 7, flex: "0 0 auto", position: "relative",
    display: "flex", alignItems: "center", justifyContent: "center",
    transition: "transform 300ms ease, box-shadow 300ms ease",
    boxShadow: highlight ? "0 0 0 2px " + t.text.accent : "0 1px 2px rgba(0,0,0,0.25)",
    fontFamily: t.font.family,
  };
  if (faceDown || !card) {
    return (
      <div className={wrap} style={{ display: "flex", flex: "0 0 auto" }}>
      <div style={{ ...base, background: t.fill.primary, border: "2px solid " + t.bg.elevated }}>
        <div style={{ width: w * 0.62, height: h * 0.7, borderRadius: 4, border: "1px solid " + t.text.onPrimary, opacity: 0.5,
          backgroundImage: "repeating-linear-gradient(45deg, transparent 0 4px, rgba(128,128,128,0.35) 4px 5px)" }} />
      </div>
      </div>
    );
  }
  const red = card.suit === "H" || card.suit === "D";
  const ink = card.rank === "0" ? t.text.accent : red ? t.text.danger : (t.kind === "dark" ? "#111111" : t.text.primary);
  const face = t.kind === "dark" ? "#F4F1EA" : "#FFFFFF";
  return (
    <div className={wrap} style={{ display: "flex", flex: "0 0 auto" }}>
    <div style={{ ...base, background: face, border: "1px solid " + (card.rank === "0" ? t.text.accent : "rgba(0,0,0,0.25)"), color: ink }}>
      <div style={{ position: "absolute", top: 3, left: 5, fontSize: small ? 11 : 14, fontWeight: 700, lineHeight: 1 }}>{card.rank}</div>
      <div style={{ fontSize: small ? 20 : 28, lineHeight: 1 }}>{SUIT_GLYPH[card.suit]}</div>
      <div style={{ position: "absolute", bottom: 3, right: 5, fontSize: small ? 11 : 14, fontWeight: 700, lineHeight: 1, transform: "rotate(180deg)" }}>{card.rank}</div>
      {seen ? <div style={{ position: "absolute", top: -7, right: -6, fontSize: 9, fontWeight: 700, padding: "1px 4px", borderRadius: 6, background: t.text.warning, color: face, letterSpacing: 0.3 }}>Seen</div> : null}
    </div>
    </div>
  );
}

function Chip({ children, tone }: { children: ReactNode; tone?: "accent" | "danger" | "success" | "warning" }) {
  const t = useGrokTheme();
  const color = tone === "danger" ? t.text.danger : tone === "success" ? t.text.success : tone === "warning" ? t.text.warning : tone === "accent" ? t.text.accent : t.text.secondary;
  const bg = tone === "danger" ? t.fill.dangerSubtle : tone === "success" ? t.fill.successSubtle : tone === "warning" ? t.fill.warningSubtle : tone === "accent" ? t.fill.accentSubtle : t.fill.secondary;
  return <span style={{ display: "inline-block", padding: "2px 8px", borderRadius: 999, background: bg, color, fontSize: 12, fontWeight: 600, whiteSpace: "nowrap" }}>{children}</span>;
}

function App() {
  const t = useGrokTheme();
  const [g, dispatch] = useReducer(reducer, undefined, initialGame);
  const [rulesOpen, setRulesOpen] = useState<boolean>(false);
  const timer = useRef<number | null>(null);
  // card id → which seat it was dealt to in the opening deal (for the fly-in animation)
  const dealtFrom = useRef<Map<number, DealTarget>>(new Map());
  const dealKey = useRef<string>("");
  {
    const key = g.uid + ":" + g.handNo;
    if (g.phase === "bet" || g.phase === "dealing") {
      if (dealKey.current !== key || g.phase === "bet") { dealtFrom.current = new Map(); dealKey.current = key; }
      if (g.phase === "dealing") {
        let n = 0;
        for (let r = 0; r < 2; r++) {
          for (const tg of DEAL_ORDER) {
            const cards = tg === "dealer" ? g.dealer : (g.hands.find((h) => h.seat === tg)?.cards ?? []);
            const c = cards[r];
            if (c && n < g.dealStep) dealtFrom.current.set(c.id, tg);
            n++;
          }
        }
      }
    }
  }
  const animFor = (c: Card, i: number, faceUp: boolean, isPlayer: boolean): { anim?: CardAnim; from?: DealTarget | "shoe" } => {
    const from = dealtFrom.current.get(c.id);
    if (from) return { anim: isPlayer && faceUp ? "dealFlip" : "deal", from };
    // later draws (hits, 2nd cửa, swaps) slide in from the shoe
    if (g.phase === "dealing" || g.phase === "bet") return {};
    return { anim: faceUp ? "drawFlip" : "draw", from: "shoe" };
  };

  useEffect(() => {
    let delay = 0;
    let act: Action | null = null;
    if (g.phase === "dealing") { delay = DEAL_STEP_MS; act = { type: "dealStep" }; }
    else if (g.phase === "ai") { delay = 750; act = { type: "aiStep" }; }
    else if (g.phase === "dealer") { delay = 800; act = { type: "dealerStep" }; }
    else if (g.phase === "reveal") { delay = g.revealStep === 0 ? 600 : 850; act = { type: "revealStep" }; }
    if (!act) return;
    const a = act;
    timer.current = window.setTimeout(() => dispatch(a), delay);
    return () => { if (timer.current !== null) window.clearTimeout(timer.current); };
  }, [g.phase, g.dealStep, g.revealStep, g.seats.coward.hits, g.seats.maniac.hits, g.seats.coward.stood, g.seats.maniac.stood, g.dealer.length, g.houseSwapAnim, g.uid, g.hands.length]);

  // watchdogs: never get stuck in an automated phase
  const progressKey = [g.phase, g.revealStep, g.seats.coward.hits, g.seats.maniac.hits, g.seats.coward.stood, g.seats.maniac.stood, g.dealer.length, g.handNo].join("|");
  useEffect(() => {
    if (g.phase !== "ai" && g.phase !== "dealer" && g.phase !== "reveal" && g.phase !== "dealing") return;
    const id = window.setTimeout(() => {
      if (g.phase === "dealing") dispatch({ type: "dealDone" });
      else if (g.phase === "reveal") dispatch({ type: "revealStep" });
      else if (g.phase === "dealer") dispatch({ type: "dealerStep" });
      else dispatch({ type: "aiStep" });
    }, 6000);
    return () => window.clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [progressKey]);

  const ph = playerHands(g);
  const ti = tableIndex(g.chips);
  const mb = minBet(g.chips);
  const unlocked = tricksUnlocked(g);
  const activeHand = ph[g.active];
  const inRound = g.phase !== "bet" && g.phase !== "won" && g.phase !== "lost";
  const revealed = (i: number): boolean => g.phase === "settle" || g.phase === "won" || g.phase === "lost" || (g.phase === "reveal" && g.revealStep > i);
  const dealerRevealed = g.phase === "settle" || g.phase === "won" || g.phase === "lost" || (g.phase === "reveal" && g.revealStep > g.hands.length);

  // deck counter
  const deckAces = g.deck.filter((c) => c.rank === "A").length;
  const deckTens = g.deck.filter(isTen).length;
  const deckLows = g.deck.filter((c) => c.rank !== "0" && c.rank !== "A" && !isTen(c) && Number(c.rank) <= 6).length;
  const deckMids = g.deck.filter((c) => !isTen(c) && c.rank !== "A" && Number(c.rank) >= 7).length;
  const deckZeros = g.deck.filter((c) => c.rank === "0").length;
  const topCard = g.deck.length ? g.deck[g.deck.length - 1] : undefined;
  const topVisible = !!topCard && topCard.rank === "0";

  const canTrick = g.phase === "play" && g.tricksLeft > 0;
  const secondOpen = ph.length > 1;

  const panel: CSSProperties = { background: t.bg.subtle, border: "1px solid " + t.border.default, borderRadius: t.radius.lg, padding: 12 };
  const muted: CSSProperties = { color: t.text.secondary, fontSize: 13 };

  function handTotalLabel(h: Hand, show: boolean): ReactNode {
    if (!show) return <Chip>{h.cards.length} cards hidden</Chip>;
    const e = evaluate(h.cards);
    if (e.kind === "quac") return <Chip tone="danger">{h.seat === "player" && g.phase !== "settle" && g.phase !== "reveal" ? "QUẮC " + e.total + " — hidden" : "QUẮC " + e.total}</Chip>;
    if (e.kind === "xibang" || e.kind === "xidach" || e.kind === "ngulinh") return <Chip tone="accent">{e.label}</Chip>;
    return <Chip>{e.total}</Chip>;
  }

  function resultChip(h: Hand): ReactNode {
    if (!h.result || (g.phase !== "settle" && h.result !== "dealerFold" && h.result !== "youFold")) return null;
    const e = evaluate(h.cards);
    const bluff = h.seat === "player" && e.kind === "quac" && h.result === "dealerFold";
    const tone = h.result === "win" || h.result === "dealerFold" ? "success" : h.result === "push" ? "warning" : "danger";
    return <Chip tone={tone}>{bluff ? "QUẮC BLUFF! +" + h.delta : resultText(h)}</Chip>;
  }

  function renderHand(h: Hand, show: boolean, title: string, selectable: boolean) {
    const isActive = g.phase === "play" && h.seat === "player" && ph[g.active] === h && h.status === "live";
    return (
      <div key={h.id}
        onClick={() => { if (selectable && h.seat === "player") dispatch({ type: "selectHand", idx: h.idx }); }}
        style={{ ...panel, cursor: selectable && h.seat === "player" && h.status === "live" ? "pointer" : "default",
          outline: isActive ? "2px solid " + t.text.accent : "none", minWidth: 170, flex: "1 1 200px" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 6, marginBottom: 8 }}>
          <span style={{ fontWeight: 600, color: t.text.primary, fontSize: 14 }}>{title}</span>
          <span style={muted}>Bet {h.stake}{h.stake !== h.bet ? " (raised)" : ""}</span>
        </div>
        <div style={{ display: "flex", gap: 5, minHeight: 80, flexWrap: "wrap" }}>
          {h.cards.map((c, i) => <PlayingCard key={c.id} card={c} faceDown={!show} small={h.cards.length > 4} highlight={show && i === h.cards.length - 1 && isActive} seen={h.seat === "player" && !!g.seen && g.seen.cardId === c.id} {...animFor(c, i, show, h.seat === "player")} />)}
        </div>
        <div style={{ display: "flex", gap: 6, flexWrap: "wrap", marginTop: 8, alignItems: "center" }}>
          {handTotalLabel(h, show)}
          {h.status === "stood" && h.seat === "player" && g.phase === "play" ? <Chip>stood</Chip> : null}
          {h.raisedByDealer && h.result === null ? <Chip tone="warning">Dealer tố</Chip> : null}
          {resultChip(h)}
          {h.note && g.phase === "settle" ? <span style={muted}>{h.note}</span> : null}
        </div>
      </div>
    );
  }

  const coward = g.hands.find((h) => h.seat === "coward");
  const maniac = g.hands.find((h) => h.seat === "maniac");
  const cowardIdx = g.hands.findIndex((h) => h.seat === "coward");
  const maniacIdx = g.hands.findIndex((h) => h.seat === "maniac");

  const phaseLabel: Record<Phase, string> = {
    bet: "Place your bet", dealing: "Dealing cards…", play: "Your turn", ai: "Other seats play…", raise: "Raise window — before the Xét",
    dealerRaise: "Nhà Cái raised you!", dealer: "Nhà Cái draws…", reveal: "Xét — revealing…", settle: "Round over",
    won: "You won the run", lost: "Run over",
  };

  const betOptions = Array.from(new Set([mb, mb * 2, mb * 4, g.chips].filter((b) => b <= g.chips && b >= mb)));
  const eActive = activeHand ? evaluate(activeHand.cards) : null;
  const canStand = !!activeHand && activeHand.status === "live" && !!eActive && (eActive.kind === "quac" || eActive.total >= 16);
  const canHit = !!activeHand && activeHand.status === "live" && activeHand.cards.length < 5;
  const raiseTargets = ph.filter((x) => !x.raisedByYou && x.result === null);
  const drTarget = g.hands.find((x) => x.id === g.raiseQueue[0]);

  return (
    <div style={{ fontFamily: t.font.family, background: t.bg.base, color: t.text.primary, padding: 16, minHeight: "100vh", boxSizing: "border-box" }}>
      <style>{[
          "@keyframes xdflip{from{transform:rotateY(90deg);opacity:0.2}to{transform:rotateY(0);opacity:1}} .xd-reveal{animation:xdflip 450ms ease-out}",
          ".xd-from-coward{--dx:120px;--dy:0px;--rot:-10deg}",
          ".xd-from-player{--dx:0px;--dy:-90px;--rot:6deg}",
          ".xd-from-maniac{--dx:-120px;--dy:0px;--rot:10deg}",
          ".xd-from-dealer{--dx:0px;--dy:70px;--rot:-6deg}",
          ".xd-from-shoe{--dx:0px;--dy:-60px;--rot:8deg}",
          "@keyframes xddeal{0%{transform:translate(var(--dx,120px),var(--dy,-160px)) scale(0.72) rotate(var(--rot,-12deg));opacity:0}55%{opacity:1}100%{transform:translate(0,0) scale(1) rotate(0deg);opacity:1}}",
          "@keyframes xddealflip{0%{transform:translate(var(--dx,120px),var(--dy,-160px)) scale(0.72) rotate(var(--rot,-12deg)) rotateY(180deg);opacity:0}50%{opacity:1}100%{transform:translate(0,0) scale(1) rotate(0deg) rotateY(0deg);opacity:1}}",
          "@keyframes xddraw{0%{transform:translate(var(--dx,80px),var(--dy,-120px)) scale(0.8) rotate(var(--rot,10deg));opacity:0}100%{transform:translate(0,0) scale(1) rotate(0);opacity:1}}",
          "@keyframes xddrawflip{0%{transform:translate(var(--dx,80px),var(--dy,-120px)) scale(0.8) rotate(var(--rot,10deg)) rotateY(160deg);opacity:0}100%{transform:translate(0,0) scale(1) rotate(0) rotateY(0);opacity:1}}",
          ".xd-deal{animation:xddeal 260ms cubic-bezier(.2,.8,.3,1) both}",
          ".xd-deal-flip{animation:xddealflip 300ms cubic-bezier(.2,.8,.3,1) both;transform-style:preserve-3d}",
          ".xd-draw{animation:xddraw 220ms cubic-bezier(.2,.8,.3,1) both}",
          ".xd-draw-flip{animation:xddrawflip 260ms cubic-bezier(.2,.8,.3,1) both}",
          "@keyframes xdshoe{0%{transform:translateY(0) scale(1)}35%{transform:translateY(-4px) scale(0.95)}100%{transform:translateY(0) scale(1)}}",
          ".xd-shoe{animation:xdshoe 130ms ease-out}",
          "@keyframes xdshoefly{0%{transform:translate(0,0) rotate(0) scale(1);opacity:0.9}100%{transform:translate(0,46px) rotate(-10deg) scale(0.8);opacity:0}}",
          ".xd-shoe-fly{position:absolute;inset:0;border-radius:7px;border:2px solid rgba(128,128,128,0.55);background:rgba(128,128,128,0.25);pointer-events:none;animation:xdshoefly 240ms ease-out both}",
          ".xd-callout{animation:xdcallout 380ms ease-out}",
          "@keyframes xdcallout{0%{transform:translateY(-4px) scale(0.96);opacity:0}100%{transform:none;opacity:1}}",
          ".xd-burn{animation:xdburn 520ms ease-out both}",
          "@keyframes xdburn{0%{transform:translateY(-14px) rotate(-8deg) scale(1.05);opacity:0}60%{opacity:1}100%{transform:translateY(6px) rotate(6deg);opacity:0.75}}",
          ".xd-mid{display:grid;grid-template-columns:minmax(0,1fr) minmax(200px,260px) minmax(0,1fr);gap:12px;align-items:center}",
          ".xd-seat-l{grid-column:1}.xd-shoe-c{grid-column:2}.xd-seat-r{grid-column:3}",
          "@media (max-width: 760px){.xd-mid{grid-template-columns:minmax(0,1fr) minmax(0,1fr)}.xd-shoe-c{grid-column:1 / -1;grid-row:1}.xd-seat-l{grid-column:1;grid-row:2}.xd-seat-r{grid-column:2;grid-row:2}}",
          "@media (max-width: 480px){.xd-mid{grid-template-columns:minmax(0,1fr)}.xd-shoe-c{grid-column:1;grid-row:1}.xd-seat-l{grid-column:1;grid-row:2}.xd-seat-r{grid-column:1;grid-row:3}}",
          "@media (prefers-reduced-motion: reduce){.xd-deal,.xd-deal-flip,.xd-draw,.xd-draw-flip,.xd-shoe,.xd-shoe-fly{animation:none}}",
        ].join("\n")}</style>
      <div style={{ maxWidth: 1100, margin: "0 auto", display: "flex", flexDirection: "column", gap: 12 }}>
        {/* Header */}
        <div style={{ display: "flex", flexWrap: "wrap", gap: 10, alignItems: "center", justifyContent: "space-between" }}>
          <div>
            <div style={{ fontSize: 24, fontWeight: 700 }}>Xì Dách — Legal Cheating</div>
            <div style={muted}>Vietnamese blackjack · 4 seats · hide your quắc, bluff the nhà cái</div>
          </div>
          <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
            <Chip tone="warning">Candles {g.candles}/3</Chip>
            <Chip tone="accent">Chips {g.chips} / {TARGET}</Chip>
            <Chip>{TABLES[ti].name} · min {mb}</Chip>
            <Chip>Hand {g.handNo}</Chip>
            <Button label={rulesOpen ? "Hide rules" : "Quick rules"} onClick={() => setRulesOpen(!rulesOpen)} />
            <Button label="New run" onClick={() => dispatch({ type: "newRun" })} icon="refresh" />
          </div>
        </div>

        {rulesOpen ? (
          <div style={panel}>
            <div style={{ fontWeight: 600, marginBottom: 6 }}>Quick rules</div>
            <div style={{ fontSize: 13, lineHeight: 1.6, color: t.text.secondary }}>
              <div><b>Goal:</b> reach 150 chips. 3 candles; going broke burns one and refills 40. Tables: under 70 → min 5, 70+ → min 10, 100+ → min 20.</div>
              <div><b>Hands:</b> Xì Bàng (A+A) beats all, pays 2×. Xì Dách (A+10/J/Q/K) pays 1.5×. Ngũ Linh (5 cards ≤ 21) beats normal hands incl. 21, pays 1.5×; lower Ngũ Linh wins. Aces: 11 with 2 cards; otherwise 10 or 1.</div>
              <div><b>Đủ tuổi:</b> you must hit below 16. Over 21 = Quắc, but you stay hidden until the Xét; two quắc push.</div>
              <div><b>Tricks (2 per round; hand 1 only Peek unless unlocked):</b> Peek = see top card · Swap = last card ↔ top of deck (or between your cửa) · Plant 0 = visible 0 on top · Open 2nd Cửa = second hand + one Swap Bets · Raise (Tố) = in the raise window, double; dealer calls (and feels pressure to draw harder on 16–17) or folds paying you half.</div>
              <div style={{ marginTop: 6 }}><b>Chiêu Nhà Cái (House counter-tricks, shown face-up by the dealer):</b> 1 on Table 1, 2 on Tables 2 &amp; 3.</div>
              <div>• <b>Burn Top (Đốt Bài):</b> after your Peek or Plant 0, the dealer may burn the top card and clear it.</div>
              <div>• <b>House Spy (Soi 1 Lá):</b> the dealer peeks at one of your cards (tagged "Seen") and uses it when deciding to raise, call or fold.</div>
              <div>• <b>House Swap (Tráo Nọc):</b> while drawing, a dealer on a weak 15–17 or quắc may swap its last card with the top of the shoe.</div>
              <div>• <b>Lock-In (Khóa Cửa, Tables 2 &amp; 3):</b> if you opened a 2nd cửa and haven't swapped bets, the dealer can lock both bets.</div>
              <div><b>Tells:</b> the Coward stands early and fidgets when weak; the Maniac chases Ngũ Linh with low cards and grins.</div>
            </div>
          </div>
        ) : null}

        {/* Poker table */}
        <div style={{ border: "1px solid " + t.border.default, background: t.bg.subtle, borderRadius: 28, padding: "18px 16px", display: "flex", flexDirection: "column", gap: 14 }}>
          {/* Top center: Nhà Cái */}
          <div style={{ display: "flex", flexWrap: "wrap", gap: 16, justifyContent: "center", alignItems: "flex-start" }}>
            <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 8, flex: "0 1 auto" }}>
              <div style={{ fontWeight: 600 }}>Nhà Cái (Dealer) {g.dealerBluff && dealerRevealed ? <Chip tone="warning">was bluffing</Chip> : null}</div>
              <div className={dealerRevealed ? "xd-reveal" : ""} style={{ display: "flex", gap: 5, minHeight: 80, flexWrap: "wrap", justifyContent: "center" }}>
                {g.dealer.length === 0 ? <span style={muted}>Waiting for the deal</span> : g.dealer.map((c, i) => (
                  <PlayingCard key={c.id + (i === g.dealer.length - 1 ? "-hs" + g.houseSwapAnim : "")} card={c} faceDown={!dealerRevealed && i > 0} {...(i === g.dealer.length - 1 && g.houseSwapAnim > 0 && !dealerRevealed ? { anim: "draw" as CardAnim, from: "shoe" as const } : animFor(c, i, dealerRevealed || i === 0, false))} />
                ))}
              </div>
              <div>
                {g.dealer.length > 0 ? (dealerRevealed ? handTotalLabel({ ...({} as Hand), cards: g.dealer, seat: "coward" }, true) : <Chip>showing {evaluate([g.dealer[0]]).total === 11 ? "A (11)" : lowVal(g.dealer[0])}</Chip>) : null}
              </div>
            </div>
              {g.house.length > 0 && g.phase !== "bet" ? (
                <div style={{ display: "flex", flexDirection: "column", gap: 6 }}>
                  <div style={{ fontSize: 12, fontWeight: 600, color: t.text.secondary }}>Chiêu Nhà Cái · {TABLES[g.houseTable].name}</div>
                  <div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>
                    {g.house.map((x) => (
                      <div key={x.id} title={HOUSE_INFO[x.id].desc} style={{ padding: "4px 8px", borderRadius: 8, border: "1px solid " + (x.used ? t.border.default : t.text.warning), background: x.used ? t.fill.secondary : t.fill.warningSubtle, opacity: x.used ? 0.6 : 1, fontSize: 12 }}>
                        <b style={{ color: t.text.primary }}>{HOUSE_INFO[x.id].name}</b> <span style={{ color: t.text.secondary }}>{HOUSE_INFO[x.id].vi}</span>{x.used ? <span style={{ color: t.text.secondary }}> · Used</span> : null}
                        <div style={{ color: t.text.secondary, fontSize: 11 }}>{HOUSE_INFO[x.id].desc}</div>
                      </div>
                    ))}
                  </div>
                  {g.houseCallout ? <div key={g.houseCallout} className="xd-callout" style={{ fontSize: 13, fontWeight: 600, color: t.text.warning }}>{g.houseCallout}</div> : null}
                </div>
              ) : null}
          </div>

          {/* Middle: Coward | Shoe | Maniac */}
          <div className="xd-mid">
            <div className="xd-seat-l" style={{ display: "flex", flexDirection: "column", gap: 6, minWidth: 0 }}>
              {coward && inRound ? (
                <>
                  {renderHand(coward, revealed(cowardIdx), "Coward (AI)", false)}
                  {g.seats.coward.stood && !revealed(cowardIdx) ? <Chip tone={g.seats.coward.tell ? "warning" : undefined}>{g.seats.coward.tell ? "😰 fidgets nervously" : "😌 calm"}</Chip> : null}
                </>
              ) : (
                <div style={{ ...panel, background: t.bg.base, textAlign: "center", color: t.text.secondary, fontSize: 13 }}>Coward (AI)</div>
              )}
            </div>
            {/* Center shoe */}
            <div className="xd-shoe-c" style={{ ...panel, background: t.bg.base, display: "flex", flexDirection: "column", alignItems: "center", textAlign: "center" }}>
              <div style={{ flex: "0 1 220px" }}>
                <div style={{ fontWeight: 600, marginBottom: 8 }}>Shoe · {g.deck.length} left</div>
                <div style={{ display: "flex", gap: 8, alignItems: "center", justifyContent: "center" }}>
                  <div key={"shoe" + g.deck.length + "-" + g.handNo} className={g.phase !== "bet" ? "xd-shoe" : undefined} style={{ display: "flex", position: "relative" }}>
                    {topVisible && topCard ? <PlayingCard card={topCard} /> : <PlayingCard faceDown />}
                    {g.phase === "dealing" ? <div key={"fly" + g.dealStep} className="xd-shoe-fly" /> : null}
                  </div>
                  {g.burned && g.phase !== "bet" ? (
                    <div key={"burn" + g.burnCount} className="xd-burn" style={{ textAlign: "center" }}>
                      <PlayingCard card={g.burned} small />
                      <div style={{ fontSize: 11, color: t.text.danger }}>burned</div>
                    </div>
                  ) : null}
                  {g.peeked && g.phase === "play" ? (
                    <div style={{ textAlign: "center" }}>
                      <PlayingCard card={g.peeked} highlight />
                      <div style={{ fontSize: 11, color: t.text.accent }}>peeked</div>
                    </div>
                  ) : null}
                </div>
                <div style={{ display: "flex", gap: 6, marginTop: 8, flexWrap: "wrap", justifyContent: "center" }}>
                  <Chip>Aces {deckAces}</Chip>
                  <Chip>10s {deckTens}</Chip>
                  <Chip>Low 2–6: {deckLows}</Chip>
                  <Chip>7–9: {deckMids}</Chip>
                  {deckZeros > 0 ? <Chip tone="accent">Planted 0s {deckZeros}</Chip> : null}
                </div>
                {topVisible ? <div style={{ fontSize: 12, color: t.text.accent, marginTop: 6 }}>A planted 0 is on top — the next draw takes it.</div> : null}
              </div>
            </div>
            <div className="xd-seat-r" style={{ display: "flex", flexDirection: "column", gap: 6, minWidth: 0 }}>
              {maniac && inRound ? (
                <>
                  {renderHand(maniac, revealed(maniacIdx), "Maniac (AI)", false)}
                  {g.seats.maniac.stood && !revealed(maniacIdx) ? <Chip tone={g.seats.maniac.tell ? "warning" : undefined}>{g.seats.maniac.tell ? "😏 grins" : "😐 shrugs"}</Chip> : null}
                </>
              ) : (
                <div style={{ ...panel, background: t.bg.base, textAlign: "center", color: t.text.secondary, fontSize: 13 }}>Maniac (AI)</div>
              )}
            </div>
          </div>

          {/* Bottom center: You */}
          <div style={{ display: "flex", gap: 12, flexWrap: "wrap", justifyContent: "center" }}>
            {inRound && ph.length > 0 ? ph.map((h, i) => (
              <div key={h.id} className={revealed(g.hands.indexOf(h)) ? "xd-reveal" : ""} style={{ flex: "0 1 280px", minWidth: 200 }}>
                {renderHand(h, true, h.idx === 0 ? (secondOpen ? "You · Cửa 1" : "You") : "You · Cửa 2", secondOpen && g.phase === "play" && i >= 0)}
              </div>
            )) : (
              <div style={{ ...panel, background: t.bg.base, textAlign: "center", color: t.text.secondary, fontSize: 13, flex: "0 1 280px" }}>You · place your bet to be dealt in</div>
            )}
          </div>
        </div>


        {/* Controls */}
        <div style={panel}>
          <div style={{ display: "flex", justifyContent: "space-between", flexWrap: "wrap", gap: 8, marginBottom: 10 }}>
            <span style={{ fontWeight: 600 }}>{phaseLabel[g.phase]}</span>
            {inRound ? <Chip tone="accent">Tricks left {g.tricksLeft}{!unlocked ? " · hand 1: Peek only" : ""}</Chip> : null}
          </div>

          {g.phase === "bet" ? (
            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
              {betOptions.map((b) => (
                <Button key={b} label={(b === g.chips ? "All in " : "Bet ") + b} variant={g.betChoice === b ? "primary" : "quiet"} onClick={() => dispatch({ type: "setBet", bet: b })} />
              ))}
              <Button label={"Deal (bet " + Math.max(mb, Math.min(g.betChoice, g.chips)) + ")"} variant="primary" icon="play" onClick={() => dispatch({ type: "deal" })} />
              <Toggle label="Unlock all 5 tricks from hand 1" value={g.unlockAll} onChange={(v: boolean) => dispatch({ type: "unlock", v })} />
            </div>
          ) : null}

          {g.phase === "dealing" ? (
            <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
              <Button label="Hit (Rút)" variant="primary" disabled onClick={() => undefined} />
              <Button label="Stand (Dằn)" disabled onClick={() => undefined} />
              <Button label="Peek · Soi Nọc" disabled onClick={() => undefined} />
              <Button label="Swap · Tráo Bài" disabled onClick={() => undefined} />
              <Button label="Plant 0 · Cài Lá 0" disabled onClick={() => undefined} />
              <Button label="Open 2nd Cửa · Mở Cửa Phụ" disabled onClick={() => undefined} />
            </div>
          ) : null}

          {g.phase === "play" ? (
            <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
              <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
                <Button label="Hit (Rút)" variant="primary" disabled={!canHit} onClick={() => dispatch({ type: "hit" })} />
                <Button label="Stand (Dằn)" disabled={!canStand} onClick={() => dispatch({ type: "stand" })} />
                {secondOpen && activeHand ? <span style={muted}>Playing {activeHand.idx === 0 ? "Cửa 1" : "Cửa 2"}</span> : null}
                {activeHand && eActive && eActive.kind !== "quac" && eActive.total < 16 ? <span style={muted}>Below 16 (đủ tuổi) — must hit.</span> : null}
              </div>
              <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
                <Button label="Peek · Soi Nọc" disabled={!canTrick || g.deck.length === 0} onClick={() => dispatch({ type: "peek" })} />
                <Button label="Swap · Tráo Bài" disabled={!canTrick} onClick={() => dispatch({ type: "swapMenu" })} />
                <Button label="Plant 0 · Cài Lá 0" disabled={!canTrick || !unlocked} onClick={() => dispatch({ type: "plant" })} />
                <Button label="Open 2nd Cửa · Mở Cửa Phụ" disabled={!canTrick || !unlocked || secondOpen || g.chips < 1} onClick={() => dispatch({ type: "openCua" })} />
                {secondOpen ? <Button label="Swap Bets · Đổi Cược" disabled={g.swapBetsUsed || g.betsLocked} onClick={() => dispatch({ type: "swapBets" })} /> : null}
              </div>
              {g.swapMode ? (
                <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
                  <span style={muted}>Swap with:</span>
                  <Button label="Top of deck" onClick={() => dispatch({ type: "swap", mode: "deck" })} />
                  <Button label="Other cửa" onClick={() => dispatch({ type: "swap", mode: "between" })} />
                  <Button label="Cancel" onClick={() => dispatch({ type: "cancelSwap" })} />
                </div>
              ) : null}
            </div>
          ) : null}

          {g.phase === "raise" ? (
            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
              {raiseTargets.map((h) => (
                <Button key={h.id} label={"Tố · Raise " + (secondOpen ? (h.idx === 0 ? "Cửa 1" : "Cửa 2") : "") + " to " + h.bet * 2} variant="primary"
                  disabled={g.chips < h.bet}
                  onClick={() => {
                    dispatch({ type: "raise", id: h.id });
                  }} />
              ))}
              {raiseTargets.some((h) => g.chips < h.bet) ? <span style={muted}>Not enough chips to cover a double.</span> : null}
              {secondOpen ? <Button label="Swap Bets · Đổi Cược" disabled={g.swapBetsUsed || g.betsLocked || ph.some((h) => h.raisedByYou)} onClick={() => dispatch({ type: "swapBets" })} /> : null}
              <Button label="Go to Xét" onClick={() => dispatch({ type: "endRaise" })} />
            </div>
          ) : null}

          {g.phase === "dealerRaise" && drTarget ? (
            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
              <span>Nhà Cái raises {handName(drTarget)} (bet {drTarget.bet}).</span>
              <Button label={"Call · " + drTarget.bet * 2} variant="primary" disabled={g.chips < drTarget.bet} onClick={() => dispatch({ type: "respond", call: true })} />
              <Button label={"Fold · lose " + Math.floor(drTarget.bet * 0.5)} onClick={() => dispatch({ type: "respond", call: false })} />
            </div>
          ) : null}

          {g.phase === "settle" ? (
            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
              <span style={{ fontWeight: 600 }}>Round {g.lastDelta >= 0 ? "+" : ""}{g.lastDelta} chips</span>
              <Button label="Next hand" variant="primary" icon="arrow-up" onClick={() => dispatch({ type: "nextHand" })} />
            </div>
          ) : null}

          {g.phase === "won" || g.phase === "lost" ? (
            <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
              <span style={{ fontWeight: 600, color: g.phase === "won" ? t.text.success : t.text.danger }}>{g.banner}</span>
              <Button label="Play again" variant="primary" icon="refresh" onClick={() => dispatch({ type: "newRun" })} />
            </div>
          ) : null}
        </div>

        {/* Log */}
        <div style={panel}>
          <div style={{ fontWeight: 600, marginBottom: 6, fontSize: 14 }}>Table log</div>
          <div style={{ maxHeight: 170, overflowY: "auto", fontSize: 13, lineHeight: 1.6 }}>
            {g.log.map((l, i) => <div key={i} style={{ color: i === 0 ? t.text.primary : t.text.secondary }}>{l}</div>)}
          </div>
        </div>
      </div>
    </div>
  );
}

export default App;
