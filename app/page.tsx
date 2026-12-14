"use client";

import { useMemo, useState } from "react";
import { ArrowDown, ArrowRight, ArrowUpRight, Heart, Menu, Search, ShoppingBag, X } from "lucide-react";

const products = [
  { id: "01", name: "Sculpted Zip Hoodie", category: "CORE / FORM 01", price: "₺4.850", tone: "Stone", image: "https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=1000&q=85" },
  { id: "02", name: "Architectural Trouser", category: "CORE / FORM 02", price: "₺3.950", tone: "Graphite", image: "https://images.unsplash.com/photo-1517438476312-10d79c077509?auto=format&fit=crop&w=1000&q=85" },
  { id: "03", name: "Essential Heavy Tee", category: "CORE / FORM 03", price: "₺1.850", tone: "Chalk", image: "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=1000&q=85" },
  { id: "04", name: "Contour Overshirt", category: "CORE / FORM 04", price: "₺5.450", tone: "Olive", image: "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=1000&q=85" }
];

export default function Home() {
  const [menuOpen, setMenuOpen] = useState(false);
  const [cart, setCart] = useState<string[]>([]);
  const [saved, setSaved] = useState<string[]>([]);
  const [searchOpen, setSearchOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [email, setEmail] = useState("");
  const [subscribed, setSubscribed] = useState(false);

  const filtered = useMemo(() => products.filter((p) => (p.name + p.category + p.tone).toLowerCase().includes(query.toLowerCase())), [query]);

  function toggleSaved(id: string) {
    setSaved((items) => items.includes(id) ? items.filter((x) => x !== id) : [...items, id]);
  }

  return (
    <main>
      <div className="announcement">COMPOSED IN CONTRAST. MADE TO MOVE. <span>DISCOVER THE NEW LANGUAGE OF FORM ↗</span></div>
      <header className="header">
        <button className="icon-button mobile-menu" aria-label="Menüyü aç" onClick={() => setMenuOpen(!menuOpen)}>{menuOpen ? <X /> : <Menu />}</button>
        <nav className="nav-left"><a href="#collection">COLLECTION</a><a href="#philosophy">PHILOSOPHY</a><a href="#journal">JOURNAL</a></nav>
        <a className="wordmark" href="#">ATLASEN<span>®</span></a>
        <div className="nav-right">
          <button className="text-button search-trigger" onClick={() => setSearchOpen(!searchOpen)}><Search size={16}/> SEARCH</button>
          <a href="#account" className="text-button account-link">ACCOUNT</a>
          <button className="bag-button" onClick={() => document.getElementById("collection")?.scrollIntoView({ behavior: "smooth" })} aria-label="Sepete git"><ShoppingBag size={17}/><span>BAG ({cart.length})</span></button>
        </div>
        {menuOpen && <div className="mobile-panel"><a onClick={() => setMenuOpen(false)} href="#collection">COLLECTION</a><a onClick={() => setMenuOpen(false)} href="#philosophy">PHILOSOPHY</a><a onClick={() => setMenuOpen(false)} href="#journal">JOURNAL</a><a href="#account">ACCOUNT</a></div>}
      </header>

      {searchOpen && <div className="search-panel"><Search size={18}/><input autoFocus value={query} onChange={(e) => setQuery(e.target.value)} placeholder="Search the collection..." /><button onClick={() => {setSearchOpen(false);setQuery("");}}><X size={18}/></button></div>}

      <section className="hero">
        <div className="hero-image" role="img" aria-label="ATLASEN contemporary fashion campaign" />
        <div className="hero-shade" />
        <div className="hero-kicker"><span>ATLASEN STUDIO — 001</span><span>ISTANBUL / EVERYWHERE</span></div>
        <div className="hero-copy">
          <p className="eyebrow light">THE ART OF CONTRAST</p>
          <h1>FORM FOLLOWS<br/><em>ATTITUDE.</em></h1>
          <p className="hero-desc">A considered balance of structure, movement<br/>and the freedom to define your own form.</p>
          <a className="light-link" href="#collection">EXPLORE THE COLLECTION <ArrowUpRight size={17}/></a>
        </div>
        <div className="hero-index"><span>01</span><span className="index-line"/><span>04</span></div>
        <div className="hero-bottom"><span>CONTEMPORARY UNIFORM / VOL. 001</span><span>SCROLL TO EXPLORE <ArrowDown size={14}/></span></div>
      </section>

      <section className="intro section-pad" id="philosophy">
        <div className="section-label"><span>01 / OUR PHILOSOPHY</span><span>DESIGNED WITH INTENTION</span></div>
        <div className="intro-grid">
          <h2>Quiet in form.<br/><em>Distinct in detail.</em></h2>
          <div className="intro-copy"><p>ATLASEN explores the space between contemporary classic and modern street culture. We create considered pieces where architectural lines meet everyday ease.</p><p>Nothing is incidental. Every proportion, texture and finish has a reason to exist.</p><a className="dark-link" href="#journal">OUR APPROACH <ArrowUpRight size={16}/></a></div>
        </div>
        <div className="intro-rule"><span>01 — FORM</span><span>02 — FUNCTION</span><span>03 — FEELING</span></div>
      </section>

      <section className="campaign">
        <div className="campaign-image" />
        <div className="campaign-note"><span className="eyebrow">A STUDY IN PROPORTION / 001</span><h3>Designed to<br/><em>be lived in.</em></h3><p>Everyday pieces. Uncommon perspective.</p><a className="light-link" href="#collection">DISCOVER THE EDIT <ArrowUpRight size={16}/></a></div>
      </section>

      <section className="collection section-pad" id="collection">
        <div className="section-label"><span>02 / THE COLLECTION</span><span>CORE SERIES — 001</span></div>
        <div className="collection-heading"><div><p className="eyebrow">THE ATLASEN UNIFORM</p><h2>Essential forms.<br/><em>Individual expression.</em></h2></div><a className="dark-link desktop-only" href="#collection">VIEW ALL PIECES <ArrowUpRight size={16}/></a></div>
        {query && <p className="results-note">{filtered.length} result(s) for “{query}”</p>}
        <div className="product-grid">
          {filtered.map((product) => <article className="product-card" key={product.id}>
            <div className="product-image-wrap"><img src={product.image} alt={product.name}/><span className="product-number">A / {product.id}</span><button className={saved.includes(product.id) ? "save-button saved" : "save-button"} onClick={() => toggleSaved(product.id)} aria-label="Favorilere ekle"><Heart size={17} fill={saved.includes(product.id) ? "currentColor" : "none"}/></button><button className="quick-add" onClick={() => setCart((items) => [...items, product.id])}>ADD TO BAG <ArrowUpRight size={14}/></button></div>
            <div className="product-meta"><div><h3>{product.name}</h3><p>{product.category} · {product.tone}</p></div><strong>{product.price}</strong></div>
          </article>)}
          {filtered.length === 0 && <p className="empty-results">No pieces found. Try another search.</p>}
        </div>
        <div className="collection-foot"><span>DESIGNED FOR MOVEMENT. REFINED FOR EVERY DAY.</span><a className="dark-link" href="#newsletter">STAY IN THE LOOP <ArrowRight size={16}/></a></div>
      </section>

      <section className="manifesto" id="journal">
        <div className="manifesto-image" />
        <div className="manifesto-copy"><p className="eyebrow light">03 / THE ATLASEN POINT OF VIEW</p><h2>Less noise.<br/><em>More meaning.</em></h2><p>We believe personal style is not about being seen. It is about knowing who you are — and choosing every detail with purpose.</p><a className="light-link" href="#newsletter">READ OUR JOURNAL <ArrowUpRight size={16}/></a></div>
      </section>

      <section className="newsletter section-pad" id="newsletter">
        <div className="section-label"><span>04 / STAY CONNECTED</span><span>NOTES FROM ATLASEN</span></div>
        <div className="newsletter-content"><div><p className="eyebrow">THE ATLASEN LETTER</p><h2>A closer look<br/><em>at what comes next.</em></h2></div><form onSubmit={(e) => {e.preventDefault(); if(email.includes("@")) setSubscribed(true);}}><label htmlFor="email">Be first to discover new releases, stories and studio notes.</label><div className="email-row"><input id="email" type="email" required value={email} onChange={(e) => setEmail(e.target.value)} placeholder="Your email address"/><button type="submit" aria-label="Abone ol"><ArrowRight/></button></div><small>{subscribed ? "Thank you. You are on the list." : "By subscribing, you agree to receive occasional updates from ATLASEN."}</small></form></div>
      </section>

      <footer className="footer">
        <div className="footer-top"><a className="footer-logo" href="#">ATLASEN<span>®</span></a><p>FORM FOLLOWS ATTITUDE.</p><a className="back-top" href="#">BACK TO TOP ↑</a></div>
        <div className="footer-bottom"><span>© 2026 ATLASEN STUDIO. ALL RIGHTS RESERVED.</span><div><a href="#privacy">PRIVACY</a><a href="#terms">TERMS</a><a href="#contact">CONTACT</a></div><span>ISTANBUL / EVERYWHERE</span></div>
      </footer>
      {cart.length > 0 && <div className="cart-toast"><ShoppingBag size={16}/> {cart.length} item(s) added to your bag <button onClick={() => setCart([])}>CLEAR</button></div>}
    </main>
  );
}