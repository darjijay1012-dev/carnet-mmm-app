/* eslint-disable */
// Huseni Hub — Profile & Account (S33-S39)

// ===== S33 Profile =====
const S33_Profile = () => {
  const menu = [
    {icon: 'box', label: 'My Orders', badge: '2 Active'},
    {icon: 'heart', label: 'Wishlist', badge: '7'},
    {icon: 'pin', label: 'Saved Addresses', badge: '2'},
    {icon: 'tag', label: 'My Coupons', badge: '3'},
    {icon: 'boxes', label: 'Bulk Order Inquiry'},
    {divider: true},
    {icon: 'help', label: 'Help & Support'},
    {icon: 'info', label: 'About Huseni Hub'},
    {icon: 'star', label: 'Rate the App'},
    {icon: 'share', label: 'Share App'},
  ];
  return (
    <div className="hh-screen" data-screen-label="33 Profile" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar dark />
      <div style={{flex: 1, overflowY: 'auto'}}>
        {/* Hero header */}
        <div style={{background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', padding: '70px 16px 56px', textAlign: 'center', borderBottomLeftRadius: 24, borderBottomRightRadius: 24, position: 'relative'}}>
          <div style={{width: 72, height: 72, borderRadius: '50%', background: '#E8A020', color: '#1A1A2E', display: 'grid', placeItems: 'center', fontSize: 26, fontWeight: 600, margin: '0 auto', border: '3px solid #fff', boxShadow: '0 8px 20px rgba(0,0,0,0.25)'}}>SH</div>
          <div style={{fontSize: 18, fontWeight: 600, color: '#fff', marginTop: 12}}>Salim Husain</div>
          <div style={{fontSize: 13, color: 'rgba(255,255,255,0.7)'}}>+91 98765 43210</div>
          <div style={{fontSize: 12, fontWeight: 600, color: '#E8A020', marginTop: 6, display: 'inline-flex', alignItems: 'center', gap: 4}}>
            Edit Profile <HHIcon name="chevron" size={12} color="#E8A020" />
          </div>
        </div>
        {/* Stats card overlapping */}
        <div className="hh-card" style={{margin: '-30px 16px 0', padding: '14px 0', display: 'flex', position: 'relative', zIndex: 5}}>
          {[
            {n: '12', l: 'Orders'},
            {n: '7', l: 'Wishlist'},
            {n: '2', l: 'Saved'},
          ].map((s, i, a) => (
            <React.Fragment key={s.l}>
              <div style={{flex: 1, textAlign: 'center'}}>
                <div style={{fontSize: 20, fontWeight: 600, letterSpacing: -0.3}}>{s.n}</div>
                <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>{s.l}</div>
              </div>
              {i < a.length - 1 && <div style={{width: 1, background: '#E8E9ED'}} />}
            </React.Fragment>
          ))}
        </div>
        {/* Menu */}
        <div className="hh-card" style={{margin: '16px 16px 0', padding: 0, overflow: 'hidden'}}>
          {menu.map((m, i) => m.divider ? (
            <div key={i} style={{height: 8, background: '#F5F3EF'}} />
          ) : (
            <div key={i} style={{display: 'flex', alignItems: 'center', gap: 12, padding: '14px 14px', borderBottom: i < menu.length - 1 && !menu[i+1]?.divider ? '1px solid #EFEEEA' : 'none'}}>
              <div style={{width: 32, height: 32, borderRadius: 8, background: '#FFF7E5', color: '#E8A020', display: 'grid', placeItems: 'center'}}>
                <HHIcon name={m.icon} size={18} color="#E8A020" />
              </div>
              <div style={{flex: 1, fontSize: 14, fontWeight: 500}}>{m.label}</div>
              {m.badge && <div style={{padding: '3px 10px', borderRadius: 100, background: m.badge === '2 Active' ? '#FFF7E5' : '#EEEDF0', color: m.badge === '2 Active' ? '#E8A020' : '#4F5369', fontSize: 11, fontWeight: 600}}>{m.badge}</div>}
              <HHIcon name="chevron" size={16} color="#9298A8" />
            </div>
          ))}
        </div>
        <div style={{textAlign: 'center', padding: '24px 0 8px', fontSize: 14, fontWeight: 500, color: '#E63946'}}>Log Out</div>
        <div style={{textAlign: 'center', fontSize: 11, color: '#9298A8', paddingBottom: 12}}>Huseni Hub v1.0.0</div>
      </div>
      <HHBottomNav active="profile" cartCount={3} />
      <div className="hh-home-indicator light" />
    </div>
  );
};

// ===== S34 Edit Profile =====
const S34_EditProfile = () => (
  <div className="hh-screen" data-screen-label="34 Edit Profile" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">Edit Profile</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      <div style={{display: 'flex', justifyContent: 'center', marginBottom: 24}}>
        <div style={{position: 'relative'}}>
          <div style={{width: 96, height: 96, borderRadius: '50%', background: '#1C2951', color: '#E8A020', display: 'grid', placeItems: 'center', fontSize: 32, fontWeight: 600}}>SH</div>
          <div style={{position: 'absolute', bottom: 0, right: 0, width: 32, height: 32, borderRadius: '50%', background: '#E8A020', display: 'grid', placeItems: 'center', border: '3px solid #F5F3EF'}}>
            <HHIcon name="camera" size={14} color="#1A1A2E" strokeWidth={2} />
          </div>
        </div>
      </div>
      <div style={{display: 'flex', flexDirection: 'column', gap: 14}}>
        <div>
          <label className="hh-input-label">Full Name</label>
          <input className="hh-input" defaultValue="Salim Husain" />
        </div>
        <div>
          <label className="hh-input-label">Email</label>
          <input className="hh-input" defaultValue="salim.h@example.com" />
        </div>
        <div>
          <label className="hh-input-label">Mobile Number</label>
          <div style={{display: 'flex', gap: 8}}>
            <input className="hh-input" defaultValue="+91 98765 43210" disabled style={{flex: 1, background: '#EEEDF0', color: '#9298A8'}} />
            <button className="hh-btn hh-btn-sm" style={{height: 56, background: '#fff', border: '1.5px solid #E8E9ED', color: '#1C2951'}}>Change</button>
          </div>
        </div>
        <div>
          <label className="hh-input-label" style={{display: 'flex', gap: 6}}>Date of Birth <span style={{color: '#9298A8', fontWeight: 400}}>(Optional)</span></label>
          <input className="hh-input" defaultValue="12 March 1992" />
        </div>
        <div>
          <label className="hh-input-label">Gender</label>
          <div style={{display: 'flex', gap: 8}}>
            <div className="hh-chip active">Male</div>
            <div className="hh-chip outline">Female</div>
            <div className="hh-chip outline">Other</div>
            <div className="hh-chip outline">Prefer not to say</div>
          </div>
        </div>
      </div>
    </div>
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED'}}>
      <button className="hh-btn hh-btn-primary full">Save Changes</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S35 Manage Addresses =====
const S35_Addresses = () => {
  const addrs = [
    {type: 'Home', name: 'Salim Husain', phone: '+91 98765 43210', addr: '12, Limdi Falia, Near M.A. Art, Godhra – 389001, Gujarat', def: true},
    {type: 'Office', name: 'Salim Husain', phone: '+91 98765 43210', addr: 'Shop 4, Pinjarwad M.G. Road, Nichawas Bazar, Godhra – 389001, Gujarat'},
  ];
  return (
    <div className="hh-screen" data-screen-label="35 Addresses" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">My Addresses</div>
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
        <div style={{fontSize: 13, color: '#4F5369', marginBottom: 12}}>You have 2 saved addresses</div>
        <div style={{display: 'flex', flexDirection: 'column', gap: 10}}>
          {addrs.map((a, i) => (
            <div key={i} className="hh-card" style={{padding: 14}}>
              <div style={{display: 'flex', alignItems: 'center', gap: 8, marginBottom: 8}}>
                <div style={{padding: '3px 10px', borderRadius: 100, background: '#1C2951', color: '#fff', fontSize: 10, fontWeight: 600}}>{a.type}</div>
                {a.def && (
                  <div style={{padding: '3px 10px', borderRadius: 100, background: '#FFF7E5', color: '#E8A020', fontSize: 10, fontWeight: 600, display: 'flex', alignItems: 'center', gap: 4}}>
                    <HHIcon name="starFill" size={10} color="#E8A020" /> Default
                  </div>
                )}
              </div>
              <div style={{fontSize: 14, fontWeight: 600}}>{a.name}</div>
              <div style={{fontSize: 12, color: '#4F5369', marginTop: 2}}>{a.phone}</div>
              <div style={{fontSize: 13, color: '#4F5369', marginTop: 6, lineHeight: 1.5}}>{a.addr}</div>
              <div style={{display: 'flex', gap: 8, marginTop: 12}}>
                <button className="hh-btn hh-btn-sm" style={{background: '#F5F3EF', color: '#1A1A2E', flex: 1, height: 36}}>
                  <HHIcon name="edit" size={14} /> Edit
                </button>
                {!a.def && <button className="hh-btn hh-btn-sm" style={{background: '#FFE5E7', color: '#E63946', flex: 1, height: 36}}>
                  <HHIcon name="trash" size={14} color="#E63946" /> Delete
                </button>}
                {!a.def && <button className="hh-btn hh-btn-sm" style={{background: '#FFF7E5', color: '#E8A020', flex: 1, height: 36, fontSize: 11}}>Set Default</button>}
              </div>
            </div>
          ))}
          <div style={{padding: 16, borderRadius: 12, border: '1.5px dashed #1C2951', background: 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8, color: '#1C2951', fontSize: 14, fontWeight: 600, marginTop: 4}}>
            <HHIcon name="plus" size={20} color="#E8A020" /> Add New Address
          </div>
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S36 Wishlist =====
const S36_Wishlist = () => (
  <div className="hh-screen" data-screen-label="36 Wishlist" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div style={{flex: 1}}>
        <div style={{fontSize: 16, fontWeight: 600}}>Wishlist <span style={{color: '#9298A8', fontWeight: 400, fontSize: 13}}>· 7 items</span></div>
      </div>
      <div style={{fontSize: 12, fontWeight: 600, color: '#E8A020'}}>Add All to Cart</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: '12px 16px 16px'}}>
      <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
        {[
          {brand: 'Classmate', name: 'Spiral Notebook A5 200 Pages', price: '₹85', mrp: '₹120', off: '29%', rating: '4.2', img: 'NB A5', v: 'cream'},
          {brand: 'Reynolds', name: '045 Carbure Pen Pack of 10', price: '₹140', mrp: '₹200', off: '30%', rating: '4.5', img: 'PEN PACK', v: 'navy'},
          {brand: 'Camlin', name: 'Geometry Box 9-piece set', price: '₹220', mrp: '₹280', off: '21%', rating: '4.4', img: 'GEOMETRY', v: 'cream'},
          {brand: 'Faber-Castell', name: '48 Sketch Pens Premium', price: '₹480', mrp: '₹560', off: '14%', rating: '4.7', img: 'SKETCH', v: 'navy'},
          {brand: 'JK', name: 'A4 Copier Paper Ream 500', price: '₹290', mrp: '₹350', rating: '4.6', img: 'A4 PAPER', v: 'default'},
          {brand: 'Camel', name: 'Watercolour 12 Shades', price: '₹180', mrp: '₹250', off: '28%', rating: '4.5', img: 'WATER COLOUR', v: 'cream'},
        ].map((p, i) => (
          <div key={i} className="hh-card" style={{overflow: 'hidden'}}>
            <div className={`hh-prod ${p.v === 'cream' ? 'cream' : p.v === 'navy' ? 'navy' : ''}`} style={{aspectRatio: 1, position: 'relative'}}>
              <div className="hh-prod-label">{p.img}</div>
              <div style={{position: 'absolute', top: 8, right: 8, width: 28, height: 28, borderRadius: '50%', background: '#fff', display: 'grid', placeItems: 'center', color: '#E63946', boxShadow: 'var(--hh-sh-1)'}}>
                <HHIcon name="close" size={14} color="#E63946" strokeWidth={2.5} />
              </div>
            </div>
            <div style={{padding: 10}}>
              <div style={{fontSize: 10.5, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.3}}>{p.brand}</div>
              <div style={{fontSize: 12.5, fontWeight: 500, marginTop: 2, lineHeight: 1.3, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden', minHeight: 32}}>{p.name}</div>
              <div style={{display: 'flex', alignItems: 'baseline', gap: 4, marginTop: 4}}>
                <span style={{fontSize: 14, fontWeight: 600}}>{p.price}</span>
                <span style={{fontSize: 11, color: '#9298A8', textDecoration: 'line-through'}}>{p.mrp}</span>
              </div>
              <button className="hh-btn hh-btn-dark" style={{width: '100%', height: 32, fontSize: 12, marginTop: 8, borderRadius: 8}}>Add to Cart</button>
            </div>
          </div>
        ))}
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S37 Help & Support =====
const S37_Help = () => {
  const faqs = [
    {q: 'How can I track my order?', open: true, a: 'Go to My Orders, tap the order, and tap "Track Live" to see real-time delivery status with your delivery agent\'s location.'},
    {q: 'What is your return policy?'},
    {q: 'How long does delivery take?'},
    {q: 'Can I cancel an order after placing it?'},
    {q: 'Do you offer bulk discounts?'},
    {q: 'Which payment methods do you accept?'},
  ];
  return (
    <div className="hh-screen" data-screen-label="37 Help" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">Help &amp; Support</div>
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
        <div style={{fontSize: 13, color: '#4F5369', marginBottom: 12}}>Get in touch with our customer support team</div>
        <div style={{display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 10, marginBottom: 24}}>
          {[
            {icon: 'chat', label: 'WhatsApp', sub: 'Chat with us', tint: '#E4F2EB', c: '#2D9B4E'},
            {icon: 'phone', label: 'Call', sub: '10am – 9pm', tint: '#FFF7E5', c: '#E8A020'},
            {icon: 'mail', label: 'Email', sub: 'Within 24h', tint: '#EBF0FF', c: '#1C2951'},
          ].map(c => (
            <div key={c.label} className="hh-card" style={{padding: 14, textAlign: 'center'}}>
              <div style={{width: 44, height: 44, borderRadius: 12, background: c.tint, color: c.c, display: 'grid', placeItems: 'center', margin: '0 auto'}}>
                <HHIcon name={c.icon} size={20} color={c.c} />
              </div>
              <div style={{fontSize: 12.5, fontWeight: 600, marginTop: 8}}>{c.label}</div>
              <div style={{fontSize: 10, color: '#9298A8', marginTop: 2}}>{c.sub}</div>
            </div>
          ))}
        </div>
        <div style={{fontSize: 15, fontWeight: 600, marginBottom: 10}}>Frequently Asked Questions</div>
        <div className="hh-card" style={{padding: 0, overflow: 'hidden'}}>
          {faqs.map((f, i) => (
            <div key={f.q} style={{borderBottom: i < faqs.length - 1 ? '1px solid #EFEEEA' : 'none'}}>
              <div style={{padding: '14px 14px', display: 'flex', alignItems: 'center', gap: 10}}>
                <div style={{flex: 1, fontSize: 13.5, fontWeight: f.open ? 600 : 500, color: '#1A1A2E'}}>{f.q}</div>
                <HHIcon name={f.open ? 'chevronDown' : 'chevron'} size={16} color="#9298A8" />
              </div>
              {f.open && f.a && (
                <div style={{padding: '0 14px 14px', fontSize: 12.5, color: '#4F5369', lineHeight: 1.55}}>{f.a}</div>
              )}
            </div>
          ))}
        </div>
        <div style={{fontSize: 15, fontWeight: 600, margin: '24px 0 10px'}}>Still need help?</div>
        <div className="hh-card" style={{padding: 14}}>
          <div>
            <label className="hh-input-label">Subject</label>
            <input className="hh-input" placeholder="What's your concern?" />
          </div>
          <div style={{marginTop: 12}}>
            <label className="hh-input-label">Order ID (Optional)</label>
            <input className="hh-input" placeholder="HH-XXXXXX" />
          </div>
          <div style={{marginTop: 12}}>
            <label className="hh-input-label">Describe Your Issue</label>
            <textarea className="hh-input" style={{height: 84, padding: 12, resize: 'none', fontFamily: 'Poppins', lineHeight: 1.5}} placeholder="Tell us more..." />
          </div>
          <button className="hh-btn hh-btn-primary full" style={{marginTop: 14}}>Raise a Ticket</button>
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S38 About =====
const S38_About = () => (
  <div className="hh-screen" data-screen-label="38 About" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">About Huseni Hub</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      {/* Brand block */}
      <div style={{padding: '24px 16px', borderRadius: 16, background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', color: '#fff', textAlign: 'center'}}>
        <div style={{width: 72, height: 72, borderRadius: 20, background: '#E8A020', color: '#1C2951', display: 'grid', placeItems: 'center', fontWeight: 700, fontSize: 38, margin: '0 auto'}}>H</div>
        <div style={{fontSize: 20, fontWeight: 600, marginTop: 12}}>Huseni Hub</div>
        <div style={{fontSize: 12, color: 'rgba(255,255,255,0.7)', marginTop: 4}}>Your Stationery, Delivered Smart.</div>
        <div style={{display: 'inline-block', marginTop: 12, padding: '4px 12px', background: 'rgba(255,255,255,0.12)', borderRadius: 100, fontSize: 11, fontWeight: 500}}>v1.0.0</div>
      </div>
      {/* Store info */}
      <div className="hh-card" style={{padding: 16, marginTop: 16}}>
        <div style={{fontSize: 11, fontWeight: 600, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.5}}>Store</div>
        <div style={{fontSize: 16, fontWeight: 600, marginTop: 6}}>Huseni Stationery &amp; Paper Mart</div>
        <div style={{display: 'flex', gap: 10, marginTop: 12, fontSize: 13, color: '#4F5369', lineHeight: 1.5}}>
          <HHIcon name="pin" size={18} color="#E8A020" />
          <div>Pinjarwad M.G. Road, Near M.A. Art,<br />Limdi Falia Nichawas Bazar,<br />Godhra – 389001, Gujarat</div>
        </div>
        <div style={{display: 'flex', gap: 10, marginTop: 12, fontSize: 13, color: '#4F5369', alignItems: 'center'}}>
          <HHIcon name="phone" size={18} color="#E8A020" />
          <div>+91 98765 43210</div>
        </div>
        <div style={{display: 'flex', gap: 10, marginTop: 12, fontSize: 13, color: '#4F5369', alignItems: 'center'}}>
          <HHIcon name="calendar" size={18} color="#E8A020" />
          <div>Mon – Sat · 10 AM – 9 PM</div>
        </div>
        <button className="hh-btn hh-btn-secondary full" style={{marginTop: 16}}>
          <HHIcon name="pin" size={16} /> Get Directions
        </button>
      </div>
      {/* Links */}
      <div className="hh-card" style={{padding: 0, marginTop: 16, overflow: 'hidden'}}>
        {[
          'Terms of Service',
          'Privacy Policy',
          'Refund & Cancellation',
          'Open Source Licenses',
        ].map((l, i, a) => (
          <div key={l} style={{padding: '14px 14px', display: 'flex', alignItems: 'center', justifyContent: 'space-between', borderBottom: i < a.length - 1 ? '1px solid #EFEEEA' : 'none'}}>
            <div style={{fontSize: 13.5, fontWeight: 500}}>{l}</div>
            <HHIcon name="chevron" size={16} color="#9298A8" />
          </div>
        ))}
      </div>
      <div style={{textAlign: 'center', padding: '20px 0 8px', fontSize: 11, color: '#9298A8'}}>Made with care in Godhra · © 2026 Huseni Hub</div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S39 Bulk Order Inquiry =====
const S39_BulkOrder = () => (
  <div className="hh-screen" data-screen-label="39 Bulk Order" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar dark />
    <div style={{padding: '8px 16px', display: 'flex', alignItems: 'center', gap: 12, position: 'absolute', top: 54, left: 0, right: 0, zIndex: 10}}>
      <div style={{width: 36, height: 36, borderRadius: '50%', background: 'rgba(255,255,255,0.2)', display: 'grid', placeItems: 'center', color: '#fff', backdropFilter: 'blur(8px)'}}><HHIcon name="back" size={18} color="#fff" /></div>
      <div style={{color: '#fff', fontWeight: 600, fontSize: 17}}>Bulk / Institutional</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column'}}>
      {/* Hero */}
      <div style={{padding: '70px 20px 24px', background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', color: '#fff', position: 'relative', overflow: 'hidden'}}>
        <div style={{position: 'absolute', right: -20, top: -10, opacity: 0.1, color: '#E8A020'}}>
          <HHIcon name="boxes" size={220} color="#E8A020" strokeWidth={1} />
        </div>
        <div style={{fontSize: 11, fontWeight: 600, color: '#E8A020', textTransform: 'uppercase', letterSpacing: 1}}>FOR INSTITUTIONS</div>
        <div style={{fontSize: 22, fontWeight: 600, marginTop: 6, lineHeight: 1.2, letterSpacing: -0.4}}>Special Prices for Bulk Buyers</div>
        <div style={{fontSize: 13, color: 'rgba(255,255,255,0.7)', marginTop: 6}}>Schools · Offices · Institutions</div>
        <div style={{display: 'inline-flex', marginTop: 14, padding: '6px 14px', background: '#E8A020', color: '#1A1A2E', borderRadius: 100, fontSize: 11, fontWeight: 700}}>MIN ORDER ₹2,000</div>
      </div>
      {/* Info chips */}
      <div style={{display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 8, padding: '12px 16px 0'}}>
        {[
          {icon: 'phone', label: 'Call back in 24h'},
          {icon: 'truck', label: 'Free delivery'},
          {icon: 'tag', label: 'Best price'},
        ].map(c => (
          <div key={c.label} className="hh-card" style={{padding: 10, textAlign: 'center'}}>
            <HHIcon name={c.icon} size={18} color="#E8A020" />
            <div style={{fontSize: 11, fontWeight: 500, marginTop: 4, lineHeight: 1.2}}>{c.label}</div>
          </div>
        ))}
      </div>
      {/* Form */}
      <div className="hh-card" style={{margin: 16, padding: 16, display: 'flex', flexDirection: 'column', gap: 14}}>
        <div style={{fontSize: 14, fontWeight: 600}}>Your Inquiry</div>
        <div>
          <label className="hh-input-label">Your Name</label>
          <input className="hh-input" placeholder="Full name" />
        </div>
        <div>
          <label className="hh-input-label">School / Company Name</label>
          <input className="hh-input" placeholder="Institution name" />
        </div>
        <div>
          <label className="hh-input-label">Products Needed</label>
          <textarea className="hh-input" style={{height: 80, padding: 12, resize: 'none', fontFamily: 'Poppins', lineHeight: 1.5}} placeholder="e.g., 200 notebooks, 50 geometry boxes, 100 ballpoint pens..." />
        </div>
        <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10}}>
          <div>
            <label className="hh-input-label">Quantity</label>
            <input className="hh-input" placeholder="500+" />
          </div>
          <div>
            <label className="hh-input-label">Required By</label>
            <div style={{position: 'relative'}}>
              <input className="hh-input" placeholder="DD / MM" />
              <HHIcon name="calendar" size={16} color="#9298A8" style={{position: 'absolute', right: 14, top: 20}} />
            </div>
          </div>
        </div>
        <div>
          <label className="hh-input-label">Contact Number</label>
          <input className="hh-input" defaultValue="+91 98765 43210" />
        </div>
        <button className="hh-btn hh-btn-primary full" style={{marginTop: 6}}>Submit Inquiry</button>
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

Object.assign(window, { S33_Profile, S34_EditProfile, S35_Addresses, S36_Wishlist, S37_Help, S38_About, S39_BulkOrder });
