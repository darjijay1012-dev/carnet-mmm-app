/* eslint-disable */
// Huseni Hub — Product Screens (S15-S19)

// ===== S15 Product Listing =====
const S15_ProductListing = () => (
  <div className="hh-screen" data-screen-label="15 Product Listing" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div style={{flex: 1, fontSize: 14, fontWeight: 500, color: '#1A1A2E', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis'}}>School Stationery <span style={{color: '#9298A8', fontWeight: 400}}>›</span> Notebooks</div>
      <div className="hh-iconbtn"><HHIcon name="sliders" /></div>
      <div className="hh-iconbtn"><HHIcon name="grid" size={20} /></div>
    </div>
    <div style={{background: '#fff', padding: '12px 0', borderBottom: '1px solid #E8E9ED'}}>
      <HHPillTabs items={['All', 'Spiral', 'Single Line', 'Square', 'Drawing', 'A4', 'A5']} active="All" />
    </div>
    <div style={{padding: '12px 16px 6px', display: 'flex', justifyContent: 'space-between'}}>
      <div style={{fontSize: 13, color: '#4F5369'}}><span style={{fontWeight: 600, color: '#1A1A2E'}}>78</span> Notebooks</div>
      <div style={{fontSize: 13, fontWeight: 500, color: '#1C2951', display: 'flex', alignItems: 'center', gap: 4}}>Sort <HHIcon name="chevronDown" size={14} /></div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: '8px 16px 16px'}}>
      <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
        <HHProductCard imgLabel="SPIRAL · A5" imgVariant="cream" brand="Classmate" name="Spiral Notebook A5 — 200 Pages" badge={{el: <span style={{padding: '3px 7px', borderRadius: 100, background: '#E8A020', color: '#1A1A2E', fontSize: 9, fontWeight: 700}}>30% OFF</span>}} />
        <HHProductCard imgLabel="LONG NB" brand="Navneet" name="Long Book 4-Line 172 Pages" price="₹65" mrp="₹85" rating="4.0" />
        <HHProductCard imgLabel="SQUARED A4" imgVariant="navy" brand="Navneet" name="Squared Notebook A4 — 160 Pages" price="₹110" mrp="₹140" rating="4.3" badge={{el: <span style={{padding: '3px 7px', borderRadius: 100, background: '#1C2951', color: '#fff', fontSize: 9, fontWeight: 700}}>NEW</span>}} />
        <HHProductCard imgLabel="DRAWING A3" imgVariant="cream" brand="Doms" name="Drawing Book A3 — 60 Pages" price="₹95" mrp="₹130" rating="4.5" />
        <HHProductCard imgLabel="REGISTER" brand="Sundaram" name="3 Quire Register Hard Bound" price="₹180" mrp="₹220" rating="4.4" />
        <HHProductCard imgLabel="EXAM PAD" imgVariant="cream" brand="Classmate" name="Exam Pad Clipboard + NB" price="₹85" mrp="₹110" rating="4.1" />
        <HHProductCard imgLabel="POCKET NB" brand="Camlin" name="Pocket Notebook A6 80 Pages" price="₹45" mrp="₹60" rating="4.2" />
        <HHProductCard imgLabel="HARD BOUND" imgVariant="navy" brand="Nightingale" name="Executive Notebook B5" price="₹240" mrp="₹290" rating="4.6" />
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S16 Product Detail =====
const S16_ProductDetail = () => (
  <div className="hh-screen" data-screen-label="16 Product Detail" style={{background: '#fff', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    {/* Top bar floating */}
    <div style={{position: 'absolute', top: 54, left: 0, right: 0, padding: '8px 16px', display: 'flex', justifyContent: 'space-between', zIndex: 20}}>
      <div style={{width: 36, height: 36, borderRadius: '50%', background: 'rgba(255,255,255,0.95)', display: 'grid', placeItems: 'center', boxShadow: 'var(--hh-sh-1)'}}><HHIcon name="back" size={18} /></div>
      <div style={{display: 'flex', gap: 8}}>
        <div style={{width: 36, height: 36, borderRadius: '50%', background: 'rgba(255,255,255,0.95)', display: 'grid', placeItems: 'center', boxShadow: 'var(--hh-sh-1)'}}><HHIcon name="share" size={16} /></div>
        <div style={{width: 36, height: 36, borderRadius: '50%', background: 'rgba(255,255,255,0.95)', display: 'grid', placeItems: 'center', boxShadow: 'var(--hh-sh-1)'}}><HHIcon name="heartFill" size={16} color="#E63946" /></div>
      </div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column'}}>
      {/* Gallery */}
      <div style={{height: 380, background: '#FAFAF8', position: 'relative'}}>
        <div className="hh-prod cream" style={{width: '100%', height: '100%'}}>
          <div className="hh-prod-label" style={{fontSize: 12, padding: '6px 12px'}}>SPIRAL NOTEBOOK A5 — HERO</div>
        </div>
        <div style={{position: 'absolute', top: 16, right: 16, padding: '4px 10px', background: 'rgba(0,0,0,0.55)', color: '#fff', borderRadius: 100, fontSize: 11, fontWeight: 600}}>3/5</div>
        <div style={{position: 'absolute', bottom: 16, left: '50%', transform: 'translateX(-50%)', display: 'flex', gap: 5}}>
          {[0,1,2,3,4].map(i => <div key={i} style={{width: i === 2 ? 18 : 6, height: 6, borderRadius: 100, background: i === 2 ? '#1C2951' : 'rgba(28,41,81,0.3)'}} />)}
        </div>
      </div>
      {/* Content */}
      <div style={{background: '#fff', borderTopLeftRadius: 24, borderTopRightRadius: 24, marginTop: -16, padding: '20px 16px 16px', position: 'relative', zIndex: 5}}>
        <div style={{fontSize: 11, color: '#9298A8', fontWeight: 400, textTransform: 'uppercase', letterSpacing: 0.6}}>Classmate</div>
        <h1 style={{fontSize: 20, fontWeight: 600, margin: '4px 0 8px', lineHeight: 1.25, letterSpacing: -0.3}}>Classmate Spiral Notebook A5 — 200 Pages, Single Line Ruling</h1>
        <div style={{display: 'flex', alignItems: 'center', gap: 6, fontSize: 13}}>
          <span className="hh-stars" style={{fontSize: 13}}>
            {[1,2,3,4].map(i => <HHIcon key={i} name="starFill" size={13} color="#E8A020" />)}
            <HHIcon name="starFill" size={13} color="#E8E9ED" />
          </span>
          <span style={{fontWeight: 600}}>4.2</span>
          <span style={{color: '#9298A8'}}>(124 ratings)</span>
        </div>
        <div style={{display: 'flex', alignItems: 'baseline', gap: 8, marginTop: 12}}>
          <span style={{fontSize: 28, fontWeight: 600, letterSpacing: -0.6}}>₹85</span>
          <span style={{fontSize: 14, color: '#9298A8', textDecoration: 'line-through'}}>₹120 MRP</span>
          <span style={{padding: '3px 8px', background: '#E8F5EE', color: '#2D9B4E', borderRadius: 6, fontSize: 11, fontWeight: 600}}>29% OFF</span>
        </div>
        <div style={{height: 1, background: '#E8E9ED', margin: '20px 0'}} />
        <div style={{fontSize: 14, fontWeight: 600, marginBottom: 10}}>Select Type</div>
        <div style={{display: 'flex', gap: 8, flexWrap: 'wrap'}}>
          <div className="hh-chip active">Single Line</div>
          <div className="hh-chip outline">Squared</div>
          <div className="hh-chip outline">Unruled</div>
          <div className="hh-chip outline">Four-Line</div>
        </div>
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 20}}>
          <div style={{fontSize: 14, fontWeight: 600}}>Quantity</div>
          <div className="hh-stepper">
            <button>−</button>
            <div className="val">1</div>
            <button className="gold">+</button>
          </div>
        </div>
        <div style={{display: 'flex', alignItems: 'center', gap: 6, marginTop: 12, fontSize: 12, color: '#F59E0B'}}>
          <HHIcon name="alert" size={14} color="#F59E0B" /> Only 12 left in stock
        </div>
        <div style={{height: 1, background: '#E8E9ED', margin: '20px 0'}} />
        {/* Tabs */}
        <div style={{display: 'flex', gap: 6, background: '#F5F3EF', padding: 4, borderRadius: 100, width: 'fit-content'}}>
          <div style={{padding: '6px 14px', borderRadius: 100, background: '#1C2951', color: '#fff', fontSize: 12, fontWeight: 600}}>Description</div>
          <div style={{padding: '6px 14px', borderRadius: 100, color: '#4F5369', fontSize: 12, fontWeight: 500}}>Specifications</div>
        </div>
        <p style={{fontSize: 14, color: '#4F5369', lineHeight: 1.6, marginTop: 12}}>
          Premium quality A5 spiral notebook with 200 pages of 70 GSM smooth, ink-friendly paper. Single-line ruling, perforated tear-off edges, and a sturdy spiral binding that lies flat for comfortable writing.
        </p>
        {/* Key features */}
        <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10, marginTop: 16}}>
          {[
            {label: '200 Pages', icon: 'paper'},
            {label: '70 GSM Paper', icon: 'check'},
            {label: 'A5 Size', icon: 'notebook'},
            {label: 'Spiral Bound', icon: 'refresh'},
          ].map(f => (
            <div key={f.label} style={{padding: 12, background: '#F5F3EF', borderRadius: 10, display: 'flex', alignItems: 'center', gap: 8}}>
              <div style={{width: 32, height: 32, borderRadius: 8, background: '#fff', display: 'grid', placeItems: 'center', color: '#E8A020'}}>
                <HHIcon name={f.icon} size={16} color="#E8A020" />
              </div>
              <div style={{fontSize: 12, fontWeight: 500}}>{f.label}</div>
            </div>
          ))}
        </div>
        {/* You may also like */}
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', margin: '24px 0 12px'}}>
          <div style={{fontSize: 16, fontWeight: 600}}>You May Also Like</div>
        </div>
      </div>
      <div className="hh-hscroll" style={{paddingBottom: 4}}>
        <div style={{minWidth: 140}}><HHProductCard imgLabel="LONG NB" brand="Navneet" name="Long Book 172 Pages" price="₹65" mrp="₹85" rating="4.0" /></div>
        <div style={{minWidth: 140}}><HHProductCard imgLabel="POCKET" brand="Camlin" name="Pocket Notebook A6" price="₹45" mrp="₹60" rating="4.2" /></div>
        <div style={{minWidth: 140}}><HHProductCard imgLabel="REGISTER" imgVariant="cream" brand="Sundaram" name="3 Quire Register" price="₹180" mrp="₹220" rating="4.4" /></div>
      </div>
      {/* Reviews */}
      <div style={{padding: '24px 16px 8px'}}>
        <div style={{fontSize: 16, fontWeight: 600, marginBottom: 12}}>Customer Reviews</div>
        <div style={{display: 'flex', alignItems: 'center', gap: 16, padding: 14, background: '#F5F3EF', borderRadius: 12}}>
          <div style={{textAlign: 'center'}}>
            <div style={{fontSize: 28, fontWeight: 600, letterSpacing: -0.5}}>4.2</div>
            <div className="hh-stars" style={{justifyContent: 'center', marginTop: 2}}>
              {[1,2,3,4].map(i => <HHIcon key={i} name="starFill" size={12} color="#E8A020" />)}
              <HHIcon name="starFill" size={12} color="#E8E9ED" />
            </div>
            <div style={{fontSize: 10, color: '#9298A8', marginTop: 2}}>124 reviews</div>
          </div>
          <div style={{flex: 1, display: 'flex', flexDirection: 'column', gap: 4}}>
            {[5,4,3,2,1].map(s => (
              <div key={s} style={{display: 'flex', alignItems: 'center', gap: 6, fontSize: 11}}>
                <span style={{width: 8}}>{s}</span>
                <HHIcon name="starFill" size={10} color="#E8A020" />
                <div style={{flex: 1, height: 5, background: '#E8E9ED', borderRadius: 100, overflow: 'hidden'}}>
                  <div style={{width: `${[68, 22, 6, 2, 2][5-s]}%`, height: '100%', background: '#E8A020'}} />
                </div>
                <span style={{color: '#9298A8', width: 24, textAlign: 'right'}}>{[68, 22, 6, 2, 2][5-s]}%</span>
              </div>
            ))}
          </div>
        </div>
        {/* Sample reviews */}
        {[
          {name: 'Riya M.', rating: 5, date: '12 May 2026', text: 'Excellent quality! Paper is smooth and pens don\'t bleed through. Will buy again.'},
          {name: 'Aman S.', rating: 4, date: '8 May 2026', text: 'Good notebook for the price. Spiral binding is sturdy.'},
        ].map(r => (
          <div key={r.name} style={{padding: '14px 0', borderBottom: '1px solid #EFEEEA'}}>
            <div style={{display: 'flex', alignItems: 'center', gap: 10}}>
              <div style={{width: 32, height: 32, borderRadius: '50%', background: '#1C2951', color: '#fff', display: 'grid', placeItems: 'center', fontSize: 11, fontWeight: 600}}>{r.name[0]}</div>
              <div>
                <div style={{fontSize: 13, fontWeight: 600}}>{r.name}</div>
                <div style={{fontSize: 11, color: '#9298A8'}}>{r.date} · <span style={{color: '#2D9B4E', fontWeight: 500}}>✓ Verified Purchase</span></div>
              </div>
              <div style={{marginLeft: 'auto'}} className="hh-stars">
                {Array.from({length: 5}).map((_, i) => <HHIcon key={i} name="starFill" size={11} color={i < r.rating ? '#E8A020' : '#E8E9ED'} />)}
              </div>
            </div>
            <div style={{fontSize: 13, color: '#4F5369', marginTop: 8, lineHeight: 1.5}}>{r.text}</div>
          </div>
        ))}
      </div>
    </div>
    {/* Sticky bottom */}
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED', display: 'flex', gap: 10, boxShadow: '0 -4px 12px rgba(0,0,0,0.04)'}}>
      <button className="hh-btn hh-btn-secondary" style={{flex: 1}}>Add to Cart</button>
      <button className="hh-btn hh-btn-primary" style={{flex: 1}}>Buy Now</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S17 Image Gallery (full-screen) =====
const S17_ImageGallery = () => (
  <div className="hh-screen" data-screen-label="17 Image Gallery" style={{background: '#0A0E1C', color: '#fff'}}>
    <HHStatusBar dark />
    <div style={{padding: '8px 16px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', position: 'absolute', top: 54, left: 0, right: 0, zIndex: 10}}>
      <div style={{width: 36, height: 36, borderRadius: '50%', background: 'rgba(255,255,255,0.12)', display: 'grid', placeItems: 'center', backdropFilter: 'blur(8px)'}}><HHIcon name="back" size={18} color="#fff" /></div>
      <div style={{display: 'flex', gap: 8, alignItems: 'center'}}>
        <div style={{padding: '6px 12px', borderRadius: 100, background: 'rgba(255,255,255,0.12)', fontSize: 12, fontWeight: 600}}>2 / 5</div>
        <div style={{width: 36, height: 36, borderRadius: '50%', background: 'rgba(255,255,255,0.12)', display: 'grid', placeItems: 'center'}}><HHIcon name="share" size={16} color="#fff" /></div>
      </div>
    </div>
    <div style={{position: 'absolute', inset: 0, display: 'grid', placeItems: 'center', padding: 24}}>
      <div className="hh-prod cream" style={{width: '100%', aspectRatio: 1, borderRadius: 12}}>
        <div className="hh-prod-label" style={{fontSize: 11}}>PRODUCT IMAGE — DETAIL VIEW</div>
      </div>
    </div>
    <div style={{position: 'absolute', bottom: 80, left: 0, right: 0, padding: '0 16px'}}>
      <div style={{display: 'flex', gap: 8, justifyContent: 'center', overflowX: 'auto'}}>
        {[0,1,2,3,4].map(i => (
          <div key={i} style={{width: 56, height: 56, borderRadius: 8, background: '#1C2951', border: i === 1 ? '2px solid #E8A020' : '2px solid transparent', flexShrink: 0, display: 'grid', placeItems: 'center', color: 'rgba(255,255,255,0.4)', fontSize: 10}}>
            {i + 1}
          </div>
        ))}
      </div>
    </div>
    <div className="hh-home-indicator light" />
  </div>
);

// ===== S18 Add to Cart Modal (M01) =====
const S18_AddToCartModal = () => (
  <div className="hh-screen" data-screen-label="18 Add to Cart" style={{background: 'rgba(10,14,28,0.5)', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end'}}>
    <HHStatusBar dark />
    <div style={{position: 'absolute', inset: 0, background: 'rgba(10,14,28,0.55)'}} />
    <div style={{position: 'relative', background: '#fff', borderTopLeftRadius: 24, borderTopRightRadius: 24, padding: '12px 16px 16px'}}>
      <div style={{width: 36, height: 4, borderRadius: 100, background: '#D0D2DA', alignSelf: 'center', margin: '0 auto 16px'}} />
      <div style={{display: 'flex', gap: 12, alignItems: 'center', paddingBottom: 16, borderBottom: '1px solid #E8E9ED'}}>
        <div className="hh-prod cream" style={{width: 72, height: 72, borderRadius: 10}}>
          <div className="hh-prod-label" style={{fontSize: 8}}>NB A5</div>
        </div>
        <div style={{flex: 1, minWidth: 0}}>
          <div style={{fontSize: 11, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.4}}>Classmate</div>
          <div style={{fontSize: 14, fontWeight: 500, lineHeight: 1.3, marginTop: 2}}>Spiral Notebook A5 — 200 Pages</div>
          <div style={{fontSize: 16, fontWeight: 600, marginTop: 4}}>₹85</div>
        </div>
      </div>
      <div style={{padding: '16px 0'}}>
        <div style={{fontSize: 13, fontWeight: 600, color: '#4F5369', marginBottom: 10}}>Select Size</div>
        <div style={{display: 'flex', gap: 8}}>
          <div className="hh-chip outline" style={{height: 36, fontSize: 13}}>A4</div>
          <div className="hh-chip active" style={{height: 36, fontSize: 13}}>A5</div>
          <div className="hh-chip outline" style={{height: 36, fontSize: 13}}>A6</div>
        </div>
      </div>
      <div style={{padding: '4px 0 16px', display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
        <div>
          <div style={{fontSize: 14, fontWeight: 600}}>Quantity</div>
          <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>12 in stock</div>
        </div>
        <div className="hh-stepper">
          <button>−</button>
          <div className="val">2</div>
          <button className="gold">+</button>
        </div>
      </div>
      <div style={{padding: '12px 0', borderTop: '1px solid #E8E9ED', display: 'flex', justifyContent: 'space-between', alignItems: 'baseline'}}>
        <div style={{fontSize: 14, color: '#4F5369'}}>Total</div>
        <div style={{fontSize: 22, fontWeight: 600, letterSpacing: -0.5}}>₹170</div>
      </div>
      <button className="hh-btn hh-btn-primary full" style={{marginTop: 8}}>Add to Cart</button>
      <button className="hh-btn hh-btn-secondary full" style={{marginTop: 8}}>Continue Shopping</button>
    </div>
    <div className="hh-home-indicator light" />
  </div>
);

// ===== S19 Write a Review =====
const S19_WriteReview = () => (
  <div className="hh-screen" data-screen-label="19 Write Review" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">Write a Review</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      <div className="hh-card" style={{padding: 12, display: 'flex', gap: 12, alignItems: 'center'}}>
        <div className="hh-prod cream" style={{width: 56, height: 56, borderRadius: 8}}>
          <div className="hh-prod-label" style={{fontSize: 8}}>NB A5</div>
        </div>
        <div style={{flex: 1}}>
          <div style={{fontSize: 11, color: '#9298A8', textTransform: 'uppercase'}}>Classmate</div>
          <div style={{fontSize: 13, fontWeight: 500, marginTop: 2}}>Spiral Notebook A5 — 200 Pages</div>
        </div>
      </div>
      <div style={{textAlign: 'center', padding: '32px 0 16px'}}>
        <div style={{fontSize: 14, fontWeight: 600, color: '#4F5369', marginBottom: 16}}>Tap to rate</div>
        <div style={{display: 'flex', justifyContent: 'center', gap: 10}}>
          {[1,2,3,4,5].map(i => (
            <HHIcon key={i} name="starFill" size={36} color={i <= 4 ? '#E8A020' : '#E8E9ED'} strokeWidth={0} />
          ))}
        </div>
        <div style={{fontSize: 13, color: '#1A1A2E', fontWeight: 600, marginTop: 12}}>Very Good</div>
      </div>
      <div>
        <label className="hh-input-label">Tell us what you think</label>
        <textarea className="hh-input" style={{height: 120, padding: 12, fontFamily: 'Poppins', resize: 'none', lineHeight: 1.5}} placeholder="What did you like? (min 20 characters)" defaultValue="Good paper quality, smooth writing. Spiral binding is sturdy and pages don't bleed." />
        <div style={{fontSize: 11, color: '#9298A8', marginTop: 4, textAlign: 'right'}}>76 / 500</div>
      </div>
      <div style={{marginTop: 16}}>
        <label className="hh-input-label">Add Photos (Optional)</label>
        <div style={{display: 'flex', gap: 8}}>
          {[0,1,2,3].map(i => (
            <div key={i} style={{width: 64, height: 64, borderRadius: 10, border: '1.5px dashed #D0D2DA', background: '#fff', display: 'grid', placeItems: 'center', color: '#9298A8'}}>
              {i === 0 ? <HHIcon name="image" size={20} /> : <HHIcon name="plus" size={18} />}
            </div>
          ))}
        </div>
      </div>
    </div>
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED'}}>
      <button className="hh-btn hh-btn-primary full">Submit Review</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

Object.assign(window, { S15_ProductListing, S16_ProductDetail, S17_ImageGallery, S18_AddToCartModal, S19_WriteReview });
