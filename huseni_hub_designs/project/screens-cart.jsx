/* eslint-disable */
// Huseni Hub — Cart & Checkout (S20-S27)

// ===== S20 Cart =====
const S20_Cart = () => {
  const items = [
    {brand: 'Classmate', name: 'Spiral Notebook A5', variant: 'Single Line · A5', qty: 2, price: 170, img: 'NB A5', imgVariant: 'cream'},
    {brand: 'Reynolds', name: 'Ball Pen Pack', variant: 'Blue · Pack of 10', qty: 1, price: 140, img: 'PEN PACK', imgVariant: 'navy'},
    {brand: 'Camlin', name: 'Geometry Box', variant: '9-piece set', qty: 1, price: 220, img: 'GEOMETRY', imgVariant: 'cream'},
    {brand: 'Doms', name: 'Drawing Book A3', variant: '60 pages', qty: 1, price: 95, img: 'DRAWING', imgVariant: 'default'},
  ];
  return (
    <div className="hh-screen" data-screen-label="20 Cart" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">My Cart <span style={{color: '#9298A8', fontWeight: 400, fontSize: 14, marginLeft: 4}}>(4 items)</span></div>
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: '12px 16px 16px'}}>
        <div style={{display: 'flex', flexDirection: 'column', gap: 8}}>
          {items.map((it, i) => (
            <div key={i} className="hh-card" style={{padding: 12, display: 'flex', gap: 12, alignItems: 'center'}}>
              <div className={`hh-prod ${it.imgVariant === 'cream' ? 'cream' : it.imgVariant === 'navy' ? 'navy' : ''}`} style={{width: 76, height: 76, borderRadius: 10}}>
                <div className="hh-prod-label" style={{fontSize: 8}}>{it.img}</div>
              </div>
              <div style={{flex: 1, minWidth: 0}}>
                <div style={{fontSize: 10.5, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.4}}>{it.brand}</div>
                <div style={{fontSize: 14, fontWeight: 500, marginTop: 2, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis'}}>{it.name}</div>
                <div style={{fontSize: 11, color: '#4F5369', marginTop: 2}}>{it.variant}</div>
                <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 8}}>
                  <div style={{fontSize: 15, fontWeight: 600}}>₹{it.price}</div>
                  <div className="hh-stepper" style={{height: 28}}>
                    <button style={{width: 24, height: 24, fontSize: 14}}>−</button>
                    <div className="val" style={{fontSize: 12, width: 22}}>{it.qty}</div>
                    <button className="gold" style={{width: 24, height: 24, fontSize: 14}}>+</button>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
        {/* Coupon */}
        <div className="hh-card" style={{padding: 12, display: 'flex', alignItems: 'center', gap: 10, marginTop: 12, border: '1px dashed #E8A020', boxShadow: 'none'}}>
          <div style={{width: 36, height: 36, borderRadius: 8, background: '#FFF7E5', display: 'grid', placeItems: 'center', color: '#E8A020'}}>
            <HHIcon name="tag" size={18} color="#E8A020" />
          </div>
          <div style={{flex: 1}}>
            <div style={{fontSize: 13.5, fontWeight: 600}}>Apply Coupon</div>
            <div style={{fontSize: 11, color: '#9298A8'}}>3 offers available for you</div>
          </div>
          <HHIcon name="chevron" size={18} color="#9298A8" />
        </div>
        {/* Price summary */}
        <div className="hh-card" style={{padding: 16, marginTop: 12}}>
          <div style={{fontSize: 15, fontWeight: 600, marginBottom: 10}}>Price Details</div>
          {[
            ['Subtotal', '₹625'],
            ['Delivery', '₹40'],
            ['Coupon (BACK20)', '− ₹50', '#2D9B4E'],
          ].map(([k, v, color]) => (
            <div key={k} style={{display: 'flex', justifyContent: 'space-between', padding: '6px 0', fontSize: 13, color: '#4F5369'}}>
              <span>{k}</span>
              <span style={{color: color || '#1A1A2E', fontWeight: 500}}>{v}</span>
            </div>
          ))}
          <div style={{height: 1, background: '#E8E9ED', margin: '8px 0'}} />
          <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline'}}>
            <div style={{fontSize: 14, fontWeight: 600}}>Total</div>
            <div style={{fontSize: 18, fontWeight: 600, letterSpacing: -0.3}}>₹615</div>
          </div>
          <div style={{padding: '10px 12px', marginTop: 12, background: '#E8F5EE', borderRadius: 8, fontSize: 11.5, color: '#2D9B4E', fontWeight: 500, display: 'flex', alignItems: 'center', gap: 6}}>
            <HHIcon name="truck" size={14} color="#2D9B4E" /> Estimated delivery: Tomorrow by 8 PM
          </div>
        </div>
      </div>
      <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED', display: 'flex', alignItems: 'center', gap: 12}}>
        <div>
          <div style={{fontSize: 11, color: '#9298A8'}}>Total</div>
          <div style={{fontSize: 18, fontWeight: 600}}>₹615</div>
        </div>
        <button className="hh-btn hh-btn-primary" style={{flex: 1}}>Proceed to Checkout →</button>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S21 Apply Coupon =====
const S21_Coupon = () => {
  const coupons = [
    {code: 'BACK20', off: '20% off on School Stationery', max: 'Max ₹100 off · Min ₹250', expires: 'Expires 31 May 2026', applied: true},
    {code: 'FIRST50', off: 'Flat ₹50 off on first order', max: 'Min ₹300', expires: 'Expires 30 Jun 2026'},
    {code: 'BULK15', off: '15% off on bulk orders', max: 'Min ₹2,000', expires: 'Expires 31 May 2026'},
    {code: 'FREESHIP', off: 'Free Delivery', max: 'Min ₹500', expires: 'Expires 30 Jun 2026'},
  ];
  return (
    <div className="hh-screen" data-screen-label="21 Apply Coupon" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">Apply Coupon</div>
      </div>
      <div style={{padding: '16px', display: 'flex', gap: 8}}>
        <div style={{flex: 1, height: 48, background: '#fff', border: '1.5px solid #E8E9ED', borderRadius: 10, padding: '0 14px', display: 'flex', alignItems: 'center'}}>
          <input style={{width: '100%', border: 'none', outline: 'none', fontFamily: 'Poppins', fontWeight: 500, fontSize: 14, letterSpacing: 0.5, textTransform: 'uppercase'}} placeholder="Enter Coupon Code" />
        </div>
        <button className="hh-btn hh-btn-dark" style={{height: 48, padding: '0 20px'}}>Apply</button>
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: '0 16px 16px'}}>
        <div style={{fontSize: 12, fontWeight: 600, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.6, padding: '8px 0 12px'}}>Available for You</div>
        <div style={{display: 'flex', flexDirection: 'column', gap: 10}}>
          {coupons.map(c => (
            <div key={c.code} className="hh-card" style={{padding: 14, display: 'flex', gap: 12, alignItems: 'flex-start', border: c.applied ? '1.5px solid #2D9B4E' : '1px solid transparent'}}>
              <div style={{width: 40, height: 40, borderRadius: 8, background: '#FFF7E5', color: '#E8A020', display: 'grid', placeItems: 'center', flexShrink: 0}}>
                <HHIcon name="tag" size={20} color="#E8A020" />
              </div>
              <div style={{flex: 1}}>
                <div style={{display: 'flex', alignItems: 'center', gap: 8}}>
                  <div style={{fontSize: 14, fontWeight: 700, color: '#1A1A2E', letterSpacing: 0.5}}>{c.code}</div>
                  <HHIcon name="copy" size={12} color="#9298A8" />
                </div>
                <div style={{fontSize: 13, fontWeight: 500, marginTop: 2}}>{c.off}</div>
                <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>{c.max}</div>
                <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>{c.expires}</div>
              </div>
              {c.applied ? (
                <div style={{padding: '6px 10px', borderRadius: 100, background: '#E8F5EE', color: '#2D9B4E', fontSize: 11, fontWeight: 600, display: 'flex', alignItems: 'center', gap: 4}}>
                  <HHIcon name="check" size={12} color="#2D9B4E" strokeWidth={2.5} /> Applied
                </div>
              ) : (
                <button className="hh-btn hh-btn-xs" style={{background: '#1C2951', color: '#fff'}}>Apply</button>
              )}
            </div>
          ))}
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== Checkout progress stepper component =====
const CheckoutStepper = ({ active }) => (
  <div style={{background: '#fff', padding: '12px 24px', display: 'flex', alignItems: 'center', borderBottom: '1px solid #E8E9ED'}}>
    {['Address', 'Payment', 'Confirm'].map((label, i) => (
      <React.Fragment key={label}>
        <div style={{display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6}}>
          <div style={{width: 28, height: 28, borderRadius: '50%', background: i <= active ? '#E8A020' : '#EEEDF0', color: i <= active ? '#1A1A2E' : '#9298A8', display: 'grid', placeItems: 'center', fontSize: 12, fontWeight: 700}}>
            {i < active ? <HHIcon name="check" size={14} strokeWidth={2.5} color="#1A1A2E" /> : i + 1}
          </div>
          <div style={{fontSize: 10, fontWeight: i === active ? 600 : 500, color: i <= active ? '#1A1A2E' : '#9298A8'}}>{label}</div>
        </div>
        {i < 2 && <div style={{flex: 1, height: 2, background: i < active ? '#E8A020' : '#E8E9ED', margin: '0 8px', marginBottom: 18}} />}
      </React.Fragment>
    ))}
  </div>
);

// ===== S22 Select Address =====
const S22_Address = () => {
  const addrs = [
    {type: 'Home', name: 'Salim Husain', phone: '+91 98765 43210', addr: '12, Limdi Falia, Near M.A. Art, Godhra – 389001, Gujarat', est: 'Delivers Tomorrow', selected: true},
    {type: 'Office', name: 'Salim Husain', phone: '+91 98765 43210', addr: 'Shop 4, Pinjarwad M.G. Road, Nichawas Bazar, Godhra – 389001, Gujarat', est: 'Delivers in 2 days'},
  ];
  return (
    <div className="hh-screen" data-screen-label="22 Address" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">Select Delivery Address</div>
      </div>
      <CheckoutStepper active={0} />
      <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
        <div style={{display: 'flex', flexDirection: 'column', gap: 10}}>
          {addrs.map((a, i) => (
            <div key={i} className="hh-card" style={{padding: 14, borderLeft: a.selected ? '3px solid #1C2951' : '3px solid transparent', display: 'flex', gap: 12}}>
              <div style={{width: 20, height: 20, borderRadius: '50%', border: `2px solid ${a.selected ? '#E8A020' : '#D0D2DA'}`, display: 'grid', placeItems: 'center', flexShrink: 0, marginTop: 2}}>
                {a.selected && <div style={{width: 10, height: 10, borderRadius: '50%', background: '#E8A020'}} />}
              </div>
              <div style={{flex: 1}}>
                <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
                  <div style={{padding: '3px 10px', borderRadius: 100, background: a.selected ? '#1C2951' : '#EEEDF0', color: a.selected ? '#fff' : '#4F5369', fontSize: 10, fontWeight: 600}}>{a.type}</div>
                  <div style={{padding: '3px 10px', borderRadius: 100, background: '#E8F5EE', color: '#2D9B4E', fontSize: 10, fontWeight: 600, display: 'flex', alignItems: 'center', gap: 4}}>
                    <HHIcon name="truck" size={10} color="#2D9B4E" /> {a.est}
                  </div>
                </div>
                <div style={{fontSize: 14, fontWeight: 600, marginTop: 8}}>{a.name} <span style={{color: '#9298A8', fontWeight: 400, fontSize: 13}}>  •  {a.phone}</span></div>
                <div style={{fontSize: 13, color: '#4F5369', marginTop: 4, lineHeight: 1.5}}>{a.addr}</div>
                <div style={{display: 'flex', gap: 16, marginTop: 10}}>
                  <div style={{fontSize: 12, fontWeight: 600, color: '#1C2951'}}>Edit</div>
                  <div style={{fontSize: 12, fontWeight: 600, color: '#E63946'}}>Delete</div>
                </div>
              </div>
            </div>
          ))}
          <div style={{padding: 14, borderRadius: 12, border: '1.5px dashed #1C2951', background: 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8, color: '#1C2951', fontSize: 14, fontWeight: 600, marginTop: 6}}>
            <HHIcon name="plus" size={20} color="#E8A020" /> Add New Address
          </div>
        </div>
      </div>
      <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED'}}>
        <button className="hh-btn hh-btn-primary full">Deliver to Selected Address</button>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S23 Add/Edit Address =====
const S23_AddAddress = () => (
  <div className="hh-screen" data-screen-label="23 Add Address" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">Add New Address</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      {/* Map preview */}
      <div style={{height: 140, borderRadius: 12, background: '#DBE2EA', position: 'relative', overflow: 'hidden', marginBottom: 16}}>
        <svg style={{position: 'absolute', inset: 0, width: '100%', height: '100%'}} viewBox="0 0 400 200" preserveAspectRatio="xMidYMid slice">
          <pattern id="mapgrid2" width="32" height="32" patternUnits="userSpaceOnUse">
            <path d="M32 0H0V32" fill="none" stroke="rgba(28,41,81,0.08)" strokeWidth="1" />
          </pattern>
          <rect width="400" height="200" fill="url(#mapgrid2)" />
          <path d="M0 100 Q100 80 200 110 T400 100" stroke="rgba(28,41,81,0.18)" strokeWidth="20" fill="none" strokeLinecap="round" />
        </svg>
        <div style={{position: 'absolute', top: '50%', left: '50%', transform: 'translate(-50%, -100%)', color: '#E63946'}}>
          <HHIcon name="pin" size={32} fill="#E63946" color="#E63946" />
        </div>
        <button className="hh-btn hh-btn-sm" style={{position: 'absolute', bottom: 12, right: 12, background: '#fff', color: '#1C2951', height: 32, fontSize: 12, fontWeight: 600, boxShadow: 'var(--hh-sh-1)'}}>
          <HHIcon name="target" size={14} color="#E8A020" /> Use Current Location
        </button>
      </div>
      <div style={{display: 'flex', flexDirection: 'column', gap: 14}}>
        <div>
          <label className="hh-input-label">Full Name</label>
          <input className="hh-input" defaultValue="Salim Husain" />
        </div>
        <div>
          <label className="hh-input-label">Mobile Number</label>
          <input className="hh-input" defaultValue="+91 98765 43210" />
        </div>
        <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
          <div>
            <label className="hh-input-label">Pincode</label>
            <input className="hh-input" defaultValue="389001" />
          </div>
          <div>
            <label className="hh-input-label">City</label>
            <input className="hh-input" defaultValue="Godhra" />
          </div>
        </div>
        <div>
          <label className="hh-input-label">Address Line 1</label>
          <input className="hh-input" defaultValue="12, Limdi Falia" />
        </div>
        <div>
          <label className="hh-input-label">Address Line 2 (Optional)</label>
          <input className="hh-input" placeholder="Apartment, suite, etc." />
        </div>
        <div>
          <label className="hh-input-label">Landmark (Optional)</label>
          <input className="hh-input" defaultValue="Near M.A. Art" />
        </div>
        <div>
          <label className="hh-input-label">Address Type</label>
          <div style={{display: 'flex', gap: 8}}>
            <div className="hh-chip active">🏠 Home</div>
            <div className="hh-chip outline">🏢 Office</div>
            <div className="hh-chip outline">📍 Other</div>
          </div>
        </div>
        <div style={{display: 'flex', alignItems: 'center', gap: 10, marginTop: 4, padding: 12, background: '#fff', borderRadius: 10}}>
          <div style={{width: 18, height: 18, borderRadius: 4, background: '#E8A020', display: 'grid', placeItems: 'center'}}>
            <HHIcon name="check" size={12} color="#1A1A2E" strokeWidth={2.5} />
          </div>
          <div style={{fontSize: 13, fontWeight: 500}}>Make this my default address</div>
        </div>
      </div>
    </div>
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED'}}>
      <button className="hh-btn hh-btn-primary full">Save Address</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S24 Payment =====
const S24_Payment = () => (
  <div className="hh-screen" data-screen-label="24 Payment" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">Payment</div>
    </div>
    <CheckoutStepper active={1} />
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      {/* Address summary */}
      <div className="hh-card" style={{padding: 14}}>
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline'}}>
          <div style={{fontSize: 11, fontWeight: 600, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.6}}>Delivering to</div>
          <div style={{fontSize: 12, fontWeight: 600, color: '#E8A020'}}>Change</div>
        </div>
        <div style={{fontSize: 13, fontWeight: 600, marginTop: 6}}>Salim Husain · Home</div>
        <div style={{fontSize: 12, color: '#4F5369', marginTop: 2}}>12, Limdi Falia, Godhra – 389001, Gujarat</div>
      </div>
      {/* Order summary */}
      <div className="hh-card" style={{padding: 14, marginTop: 10}}>
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
          <div style={{display: 'flex', alignItems: 'center', gap: -8}}>
            {[0,1,2].map(i => (
              <div key={i} className={`hh-prod ${i === 1 ? 'cream' : i === 2 ? 'navy' : ''}`} style={{width: 40, height: 40, borderRadius: 8, marginLeft: i > 0 ? -10 : 0, border: '2px solid #fff'}}>
                <div className="hh-prod-label" style={{fontSize: 6}}>{i + 1}</div>
              </div>
            ))}
            <div style={{marginLeft: 10, fontSize: 12, color: '#4F5369', fontWeight: 500}}>+ 2 more items</div>
          </div>
          <HHIcon name="chevronDown" size={18} color="#9298A8" />
        </div>
        <div style={{height: 1, background: '#E8E9ED', margin: '12px 0'}} />
        {[['Subtotal', '₹625'], ['Delivery', '₹40'], ['Coupon', '− ₹50', '#2D9B4E']].map(([k,v,c]) => (
          <div key={k} style={{display: 'flex', justifyContent: 'space-between', fontSize: 12.5, padding: '4px 0', color: '#4F5369'}}>
            <span>{k}</span><span style={{color: c || '#1A1A2E', fontWeight: 500}}>{v}</span>
          </div>
        ))}
        <div style={{height: 1, background: '#E8E9ED', margin: '6px 0'}} />
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline'}}>
          <div style={{fontSize: 14, fontWeight: 600}}>Total</div>
          <div style={{fontSize: 17, fontWeight: 600}}>₹615</div>
        </div>
      </div>
      {/* Payment methods */}
      <div style={{fontSize: 16, fontWeight: 600, padding: '20px 0 10px'}}>Select Payment Method</div>
      <div className="hh-card" style={{padding: 14, border: '2px solid #1C2951'}}>
        <div style={{display: 'flex', gap: 12, alignItems: 'flex-start'}}>
          <div style={{width: 20, height: 20, borderRadius: '50%', border: '2px solid #E8A020', display: 'grid', placeItems: 'center', flexShrink: 0, marginTop: 2}}>
            <div style={{width: 10, height: 10, borderRadius: '50%', background: '#E8A020'}} />
          </div>
          <div style={{flex: 1}}>
            <div style={{display: 'flex', alignItems: 'center', gap: 8}}>
              <div style={{fontSize: 14, fontWeight: 600}}>Online Payment</div>
              <div style={{padding: '2px 8px', borderRadius: 100, background: '#E8F5EE', color: '#2D9B4E', fontSize: 9.5, fontWeight: 600}}>SECURE &amp; FAST</div>
            </div>
            <div style={{fontSize: 11.5, color: '#4F5369', marginTop: 2}}>UPI, Cards, Net Banking, Wallets</div>
            <div style={{display: 'flex', gap: 6, marginTop: 10, flexWrap: 'wrap'}}>
              {['UPI', 'VISA', 'Mastercard', 'RuPay', 'Paytm'].map(m => (
                <div key={m} style={{padding: '3px 8px', background: '#F5F3EF', borderRadius: 4, fontSize: 9, fontWeight: 600, color: '#1C2951', fontFamily: 'JetBrains Mono'}}>{m}</div>
              ))}
            </div>
          </div>
        </div>
      </div>
      <div className="hh-card" style={{padding: 14, marginTop: 10}}>
        <div style={{display: 'flex', gap: 12, alignItems: 'flex-start'}}>
          <div style={{width: 20, height: 20, borderRadius: '50%', border: '2px solid #D0D2DA', flexShrink: 0, marginTop: 2}} />
          <div style={{flex: 1}}>
            <div style={{display: 'flex', alignItems: 'center', gap: 8}}>
              <HHIcon name="box" size={16} color="#E8A020" />
              <div style={{fontSize: 14, fontWeight: 600}}>Cash on Delivery</div>
            </div>
            <div style={{fontSize: 11.5, color: '#4F5369', marginTop: 2}}>Pay ₹615 when your order arrives</div>
            <div style={{fontSize: 11, color: '#2D9B4E', marginTop: 6, fontWeight: 500}}>✓ Available for this order</div>
          </div>
        </div>
      </div>
    </div>
    <div style={{padding: '8px 16px 12px', background: '#fff', borderTop: '1px solid #E8E9ED'}}>
      <div style={{display: 'flex', alignItems: 'center', gap: 6, fontSize: 11, color: '#4F5369', marginBottom: 8, justifyContent: 'center'}}>
        <HHIcon name="lock" size={12} color="#4F5369" /> Secure Checkout
      </div>
      <button className="hh-btn hh-btn-primary full">Place Order — ₹615</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S25 Payment Processing =====
const S25_Processing = () => (
  <div className="hh-screen" data-screen-label="25 Processing" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: 32}}>
      <div style={{position: 'relative', width: 120, height: 120, marginBottom: 32}}>
        <div style={{position: 'absolute', inset: 0, borderRadius: '50%', border: '3px solid #E8E9ED'}} />
        <div style={{position: 'absolute', inset: 0, borderRadius: '50%', border: '3px solid transparent', borderTopColor: '#E8A020', borderRightColor: '#E8A020', transform: 'rotate(45deg)'}} />
        <div style={{position: 'absolute', inset: 18, borderRadius: '50%', background: '#1C2951', display: 'grid', placeItems: 'center'}}>
          <HHIcon name="lock" size={32} color="#E8A020" />
        </div>
      </div>
      <h2 style={{fontSize: 20, fontWeight: 600, margin: 0, textAlign: 'center', letterSpacing: -0.3}}>Completing your payment securely...</h2>
      <p style={{fontSize: 13, color: '#4F5369', textAlign: 'center', margin: '8px 0 0', maxWidth: 280, lineHeight: 1.5}}>Don't close the app or press back. This will only take a few seconds.</p>
      <div style={{marginTop: 32, padding: '10px 16px', background: '#fff', borderRadius: 12, display: 'flex', alignItems: 'center', gap: 10, boxShadow: 'var(--hh-sh-1)'}}>
        <HHIcon name="lock" size={16} color="#2D9B4E" />
        <div style={{fontSize: 12, color: '#1A1A2E'}}>Secured by <span style={{fontWeight: 600}}>Razorpay</span></div>
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S26 Order Confirmation =====
const S26_Confirmation = () => (
  <div className="hh-screen" data-screen-label="26 Confirmation" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{flex: 1, overflowY: 'auto', display: 'flex', flexDirection: 'column'}}>
      {/* Hero with checkmark */}
      <div style={{padding: '40px 24px 24px', textAlign: 'center', position: 'relative'}}>
        <svg style={{position: 'absolute', top: 20, left: 20, right: 20, height: 180}} viewBox="0 0 300 200">
          {/* confetti dots */}
          {[
            [40, 30, '#E8A020'], [60, 100, '#E63946'], [50, 160, '#2D9B4E'], [240, 30, '#1C2951'], [260, 100, '#E8A020'], [250, 160, '#E63946'],
            [120, 20, '#2D9B4E'], [180, 20, '#1C2951'], [120, 180, '#E8A020'], [180, 180, '#E63946']
          ].map(([x, y, c], i) => <circle key={i} cx={x} cy={y} r={4} fill={c} opacity={0.7} />)}
        </svg>
        <div style={{width: 100, height: 100, borderRadius: '50%', background: '#E8A020', display: 'grid', placeItems: 'center', margin: '0 auto', boxShadow: '0 12px 32px rgba(232,160,32,0.35)', position: 'relative'}}>
          <HHIcon name="check" size={56} color="#1A1A2E" strokeWidth={3} />
        </div>
        <h1 style={{fontSize: 28, fontWeight: 600, margin: '24px 0 4px', letterSpacing: -0.6}}>Order Placed!</h1>
        <p style={{fontSize: 13, color: '#4F5369', margin: 0}}>Thank you for shopping with Huseni Hub.</p>
        <div style={{display: 'inline-flex', alignItems: 'center', gap: 8, marginTop: 16, padding: '8px 14px', background: '#fff', borderRadius: 100, boxShadow: 'var(--hh-sh-1)'}}>
          <div style={{fontSize: 13, fontWeight: 600, color: '#1C2951'}}>Order ID: HH-028491</div>
          <HHIcon name="copy" size={14} color="#9298A8" />
        </div>
      </div>
      <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10, padding: '0 16px'}}>
        <div className="hh-card" style={{padding: 14}}>
          <HHIcon name="calendar" size={20} color="#E8A020" />
          <div style={{fontSize: 10.5, color: '#9298A8', marginTop: 6}}>Expected Delivery</div>
          <div style={{fontSize: 14, fontWeight: 600, marginTop: 2}}>Tomorrow, 17 May</div>
        </div>
        <div className="hh-card" style={{padding: 14}}>
          <HHIcon name="pin" size={20} color="#E8A020" />
          <div style={{fontSize: 10.5, color: '#9298A8', marginTop: 6}}>Delivery To</div>
          <div style={{fontSize: 14, fontWeight: 600, marginTop: 2}}>Godhra – 389001</div>
        </div>
      </div>
      <div className="hh-card" style={{margin: '12px 16px', padding: 14}}>
        <div style={{fontSize: 11, fontWeight: 600, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.5}}>Delivering To</div>
        <div style={{fontSize: 13, fontWeight: 600, marginTop: 6}}>Salim Husain</div>
        <div style={{fontSize: 12, color: '#4F5369', marginTop: 2}}>12, Limdi Falia, Near M.A. Art, Godhra – 389001, Gujarat</div>
        <div style={{height: 1, background: '#E8E9ED', margin: '12px 0'}} />
        <div style={{fontSize: 11, fontWeight: 600, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.5, marginBottom: 8}}>Items (4)</div>
        <div style={{display: 'flex', gap: 8}}>
          {['NB', 'PEN', 'GEO', 'DR'].map((l, i) => (
            <div key={i} className={`hh-prod ${i === 1 ? 'navy' : i === 2 ? 'cream' : ''}`} style={{width: 56, height: 56, borderRadius: 8}}>
              <div className="hh-prod-label" style={{fontSize: 8}}>{l}</div>
            </div>
          ))}
        </div>
      </div>
    </div>
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED', display: 'flex', flexDirection: 'column', gap: 8}}>
      <button className="hh-btn hh-btn-primary full">Track My Order</button>
      <button className="hh-btn hh-btn-secondary full">Continue Shopping</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S27 COD Confirmation =====
const S27_CODConfirm = () => (
  <div className="hh-screen" data-screen-label="27 COD Confirm" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">Confirm COD Order</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      <div style={{padding: 16, borderRadius: 12, background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', color: '#fff'}}>
        <div style={{display: 'flex', alignItems: 'center', gap: 12}}>
          <div style={{width: 48, height: 48, borderRadius: 12, background: 'rgba(232,160,32,0.2)', display: 'grid', placeItems: 'center', color: '#E8A020'}}>
            <HHIcon name="box" size={26} color="#E8A020" />
          </div>
          <div>
            <div style={{fontSize: 11, color: 'rgba(255,255,255,0.65)', textTransform: 'uppercase', letterSpacing: 0.6}}>Cash on Delivery</div>
            <div style={{fontSize: 22, fontWeight: 600, marginTop: 2}}>₹615 due at delivery</div>
          </div>
        </div>
      </div>
      <div className="hh-card" style={{padding: 16, marginTop: 12}}>
        <div style={{fontSize: 14, fontWeight: 600, marginBottom: 12}}>Before You Confirm</div>
        {[
          'Keep ₹615 ready in cash at delivery',
          'Our agent will collect cash on arrival',
          'No partial payments — exact amount only',
          'You can refuse the order at the door if anything is wrong',
        ].map((t, i) => (
          <div key={i} style={{display: 'flex', gap: 10, padding: '8px 0'}}>
            <div style={{width: 20, height: 20, borderRadius: '50%', background: '#E8F5EE', color: '#2D9B4E', display: 'grid', placeItems: 'center', flexShrink: 0, marginTop: 2}}>
              <HHIcon name="check" size={12} color="#2D9B4E" strokeWidth={3} />
            </div>
            <div style={{fontSize: 13, color: '#1A1A2E', lineHeight: 1.5}}>{t}</div>
          </div>
        ))}
      </div>
      <div style={{display: 'flex', alignItems: 'center', gap: 10, marginTop: 16, padding: 14, background: '#fff', borderRadius: 10, border: '1.5px solid #1C2951'}}>
        <div style={{width: 22, height: 22, borderRadius: 6, background: '#1C2951', display: 'grid', placeItems: 'center'}}>
          <HHIcon name="check" size={14} color="#fff" strokeWidth={2.5} />
        </div>
        <div style={{fontSize: 13, fontWeight: 500}}>I agree to pay ₹615 on delivery</div>
      </div>
    </div>
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED', display: 'flex', flexDirection: 'column', gap: 8}}>
      <button className="hh-btn hh-btn-primary full">Confirm Order</button>
      <button className="hh-btn hh-btn-ghost full" style={{color: '#E63946'}}>Cancel</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

Object.assign(window, { S20_Cart, S21_Coupon, S22_Address, S23_AddAddress, S24_Payment, S25_Processing, S26_Confirmation, S27_CODConfirm, CheckoutStepper });
