/* eslint-disable */
// Huseni Hub — Utility (S40-S42) + Rate App Modal (M02)

// ===== S40 Offers & Deals =====
const S40_Offers = () => {
  const coupons = [
    {code: 'BACK20', off: '20% off', desc: 'School Stationery', expires: 'Expires 31 May', tint: '#FFF7E5', accent: '#E8A020'},
    {code: 'FIRST50', off: 'Flat ₹50 off', desc: 'On first order', expires: 'Expires 30 Jun', tint: '#E4F2EB', accent: '#2D9B4E'},
    {code: 'BULK15', off: '15% off', desc: 'Bulk orders over ₹2,000', expires: 'Expires 31 May', tint: '#EBF0FF', accent: '#1C2951'},
    {code: 'FREESHIP', off: 'Free Delivery', desc: 'On orders above ₹500', expires: 'Expires 30 Jun', tint: '#F2E2E5', accent: '#E63946'},
  ];
  return (
    <div className="hh-screen" data-screen-label="40 Offers" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">Offers &amp; Deals</div>
      </div>
      <div style={{flex: 1, overflowY: 'auto'}}>
        {/* Hero banner */}
        <div style={{margin: 16, padding: 20, borderRadius: 16, background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', color: '#fff', position: 'relative', overflow: 'hidden'}}>
          <div style={{position: 'absolute', right: -30, top: -30, width: 150, height: 150, borderRadius: '50%', background: 'rgba(232,160,32,0.15)'}} />
          <div style={{position: 'absolute', right: 0, bottom: -40, width: 120, height: 120, borderRadius: '50%', background: 'rgba(232,160,32,0.1)'}} />
          <div style={{position: 'relative', zIndex: 1}}>
            <div style={{fontSize: 11, fontWeight: 600, color: '#E8A020', textTransform: 'uppercase', letterSpacing: 1}}>FLASH SALE</div>
            <div style={{fontSize: 24, fontWeight: 600, marginTop: 6, letterSpacing: -0.5}}>Up to 40% off Art Supplies</div>
            <div style={{fontSize: 13, color: 'rgba(255,255,255,0.7)', marginTop: 4}}>Watercolours · Sketch pens · Drawing books</div>
            {/* Countdown */}
            <div style={{display: 'flex', gap: 8, marginTop: 14}}>
              {[['04','HRS'], ['28','MIN'], ['16','SEC']].map(([n,l]) => (
                <div key={l} style={{padding: '6px 10px', background: 'rgba(0,0,0,0.25)', borderRadius: 8, textAlign: 'center', minWidth: 48}}>
                  <div style={{fontSize: 16, fontWeight: 600, fontFamily: 'JetBrains Mono'}}>{n}</div>
                  <div style={{fontSize: 8, color: 'rgba(255,255,255,0.6)', letterSpacing: 0.5}}>{l}</div>
                </div>
              ))}
            </div>
          </div>
        </div>
        {/* Active coupons */}
        <div className="hh-section-h"><h3>Active Coupons</h3></div>
        <div style={{padding: '0 16px', display: 'flex', flexDirection: 'column', gap: 10}}>
          {coupons.map(c => (
            <div key={c.code} className="hh-card" style={{padding: 0, overflow: 'hidden', display: 'flex'}}>
              <div style={{width: 90, background: c.tint, color: c.accent, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: 12, position: 'relative'}}>
                <HHIcon name="tag" size={22} color={c.accent} />
                <div style={{fontSize: 12, fontWeight: 700, marginTop: 6, textAlign: 'center', lineHeight: 1.2}}>{c.off}</div>
                {/* Dashed connector */}
                <div style={{position: 'absolute', right: -1, top: 8, bottom: 8, width: 2, background: 'repeating-linear-gradient(to bottom, #E8E9ED 0 4px, transparent 4px 8px)'}} />
              </div>
              <div style={{flex: 1, padding: 12, display: 'flex', flexDirection: 'column', justifyContent: 'space-between'}}>
                <div>
                  <div style={{fontSize: 14, fontWeight: 700, color: '#1A1A2E', letterSpacing: 0.5}}>{c.code}</div>
                  <div style={{fontSize: 12, color: '#4F5369', marginTop: 2}}>{c.desc}</div>
                </div>
                <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
                  <div style={{fontSize: 10.5, color: '#9298A8'}}>{c.expires}</div>
                  <button className="hh-btn hh-btn-xs" style={{background: '#1C2951', color: '#fff', height: 26, fontSize: 11}}>Apply</button>
                </div>
              </div>
            </div>
          ))}
        </div>
        {/* Combo deals */}
        <div className="hh-section-h"><h3>Combo Deals 🎁</h3><a>See All →</a></div>
        <div style={{padding: '0 16px 16px', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
          <HHProductCard imgLabel="SCHOOL KIT" imgVariant="cream" brand="Huseni Combo" name="Class 8 Complete School Kit" price="₹890" mrp="₹1,200" off="26%" rating="4.7" badge={{el: <span style={{padding: '3px 8px', borderRadius: 100, background: '#E8A020', fontSize: 9, fontWeight: 700, color: '#1A1A2E'}}>COMBO</span>}} />
          <HHProductCard imgLabel="ART KIT" imgVariant="cream" brand="Huseni Combo" name="Premium Art Combo 24-piece" price="₹620" mrp="₹850" off="27%" rating="4.6" badge={{el: <span style={{padding: '3px 8px', borderRadius: 100, background: '#E8A020', fontSize: 9, fontWeight: 700, color: '#1A1A2E'}}>COMBO</span>}} />
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S41 No Internet =====
const S41_NoInternet = () => (
  <div className="hh-screen" data-screen-label="41 No Internet" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: 32, textAlign: 'center'}}>
      <div style={{width: 140, height: 140, borderRadius: '50%', background: '#EEEDF0', display: 'grid', placeItems: 'center', color: '#9298A8', position: 'relative'}}>
        <HHIcon name="wifiOff" size={64} color="#9298A8" strokeWidth={1.5} />
      </div>
      <h1 style={{fontSize: 22, fontWeight: 600, margin: '24px 0 8px', letterSpacing: -0.3}}>You're Offline</h1>
      <p style={{fontSize: 14, color: '#4F5369', margin: 0, maxWidth: 280, lineHeight: 1.5}}>Check your internet connection and try again. Some cached content may still be available.</p>
      <button className="hh-btn hh-btn-primary" style={{marginTop: 28, padding: '0 36px'}}>
        <HHIcon name="refresh" size={16} /> Retry
      </button>
      <div style={{marginTop: 16, fontSize: 13, fontWeight: 500, color: '#1C2951'}}>Browse cached items →</div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S42 Error =====
const S42_Error = () => (
  <div className="hh-screen" data-screen-label="42 Error" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: 32, textAlign: 'center'}}>
      <div style={{width: 140, height: 140, borderRadius: '50%', background: '#FFE5E7', display: 'grid', placeItems: 'center', color: '#E63946', position: 'relative'}}>
        <HHIcon name="alert" size={56} color="#E63946" strokeWidth={1.8} />
      </div>
      <h1 style={{fontSize: 22, fontWeight: 600, margin: '24px 0 8px', letterSpacing: -0.3}}>Something Went Wrong</h1>
      <p style={{fontSize: 14, color: '#4F5369', margin: 0, maxWidth: 280, lineHeight: 1.5}}>We're on it. Please try again in a moment. If the problem persists, contact our support team.</p>
      <div style={{marginTop: 16, padding: '4px 12px', background: '#fff', borderRadius: 6, fontFamily: 'JetBrains Mono', fontSize: 11, color: '#9298A8'}}>Error code: HH-ERR-503</div>
      <div style={{display: 'flex', gap: 8, marginTop: 28, width: '100%'}}>
        <button className="hh-btn hh-btn-secondary" style={{flex: 1}}>Go to Home</button>
        <button className="hh-btn hh-btn-primary" style={{flex: 1}}>Retry</button>
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== M02 Rate the App =====
const M02_RateApp = () => (
  <div className="hh-screen" data-screen-label="M02 Rate App" style={{background: 'rgba(10,14,28,0.55)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 24}}>
    <HHStatusBar dark />
    <div style={{position: 'absolute', inset: 0, background: 'rgba(10,14,28,0.55)'}} />
    <div style={{position: 'relative', background: '#fff', borderRadius: 20, padding: 24, width: '100%', maxWidth: 320, textAlign: 'center'}}>
      <div style={{width: 56, height: 56, borderRadius: 14, background: '#1C2951', color: '#E8A020', display: 'grid', placeItems: 'center', fontSize: 30, fontWeight: 700, margin: '0 auto'}}>H</div>
      <h2 style={{fontSize: 20, fontWeight: 600, margin: '16px 0 6px', letterSpacing: -0.3}}>Enjoying Huseni Hub?</h2>
      <p style={{fontSize: 13, color: '#4F5369', margin: '0 0 20px'}}>Rate us and help others discover us!</p>
      <div style={{display: 'flex', justifyContent: 'center', gap: 6}}>
        {[1,2,3,4,5].map(i => (
          <HHIcon key={i} name="starFill" size={36} color={i <= 4 ? '#E8A020' : '#E8E9ED'} strokeWidth={0} />
        ))}
      </div>
      <textarea className="hh-input" style={{height: 70, padding: 10, fontSize: 12.5, marginTop: 16, resize: 'none', fontFamily: 'Poppins', lineHeight: 1.4}} placeholder="Tell us what we can improve" />
      <button className="hh-btn hh-btn-primary full" style={{marginTop: 14}}>Submit Rating</button>
      <div style={{fontSize: 13, fontWeight: 500, color: '#9298A8', marginTop: 12}}>Maybe Later</div>
    </div>
    <div className="hh-home-indicator light" />
  </div>
);

Object.assign(window, { S40_Offers, S41_NoInternet, S42_Error, M02_RateApp });
