/* eslint-disable */
// Huseni Hub — Order Management (S28-S32)

// ===== S28 My Orders =====
const S28_MyOrders = () => {
  const orders = [
    {id: 'HH-028491', items: 4, total: 615, date: '15 May 2026', status: 'Out for Delivery', statusBg: '#FFF7E5', statusColor: '#E8A020', active: true, pay: 'Online'},
    {id: 'HH-028412', items: 2, total: 240, date: '12 May 2026', status: 'Dispatched', statusBg: '#EBF0FF', statusColor: '#1C2951', active: true, pay: 'UPI'},
    {id: 'HH-028201', items: 6, total: 890, date: '5 May 2026', status: 'Delivered', statusBg: '#E8F5EE', statusColor: '#2D9B4E', pay: 'COD'},
    {id: 'HH-028012', items: 3, total: 420, date: '28 Apr 2026', status: 'Delivered', statusBg: '#E8F5EE', statusColor: '#2D9B4E', pay: 'Online'},
    {id: 'HH-027892', items: 1, total: 85, date: '20 Apr 2026', status: 'Cancelled', statusBg: '#FFE5E7', statusColor: '#E63946', pay: 'UPI'},
  ];
  return (
    <div className="hh-screen" data-screen-label="28 My Orders" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">My Orders</div>
      </div>
      {/* Tabs */}
      <div style={{display: 'flex', gap: 0, padding: '0 16px', background: '#fff', borderBottom: '1px solid #E8E9ED', overflowX: 'auto'}}>
        {[{l: 'All', active: true}, {l: 'Active'}, {l: 'Delivered'}, {l: 'Cancelled'}, {l: 'Returns'}].map(t => (
          <div key={t.l} style={{padding: '14px 16px', fontSize: 13, fontWeight: t.active ? 600 : 400, color: t.active ? '#1A1A2E' : '#9298A8', borderBottom: t.active ? '3px solid #E8A020' : '3px solid transparent', whiteSpace: 'nowrap'}}>{t.l}</div>
        ))}
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: '12px 16px 16px'}}>
        <div style={{display: 'flex', flexDirection: 'column', gap: 10}}>
          {orders.map(o => (
            <div key={o.id} className="hh-card" style={{padding: 14}}>
              <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start'}}>
                <div style={{display: 'flex', alignItems: 'center'}}>
                  {['NB','PEN','GEO'].slice(0, Math.min(3, o.items)).map((l, i) => (
                    <div key={i} className={`hh-prod ${i === 1 ? 'cream' : i === 2 ? 'navy' : ''}`} style={{width: 40, height: 40, borderRadius: 8, marginLeft: i > 0 ? -10 : 0, border: '2px solid #fff'}}>
                      <div className="hh-prod-label" style={{fontSize: 7}}>{l}</div>
                    </div>
                  ))}
                  {o.items > 3 && <div style={{width: 40, height: 40, borderRadius: 8, marginLeft: -10, background: '#EEEDF0', border: '2px solid #fff', display: 'grid', placeItems: 'center', fontSize: 11, fontWeight: 600, color: '#4F5369'}}>+{o.items - 3}</div>}
                </div>
                <div style={{padding: '4px 10px', borderRadius: 100, background: o.statusBg, color: o.statusColor, fontSize: 11, fontWeight: 600}}>{o.status}</div>
              </div>
              <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginTop: 12}}>
                <div>
                  <div style={{fontSize: 13, fontWeight: 600}}>Order #{o.id}</div>
                  <div style={{fontSize: 11, color: '#4F5369', marginTop: 2}}>{o.items} items · ₹{o.total} · {o.pay}</div>
                </div>
                <div style={{fontSize: 11, color: '#9298A8'}}>{o.date}</div>
              </div>
              <div style={{height: 1, background: '#E8E9ED', margin: '12px 0'}} />
              <div style={{display: 'flex', gap: 8}}>
                <button className="hh-btn hh-btn-secondary hh-btn-sm" style={{flex: 1}}>{o.active ? 'Track Order' : 'View Details'}</button>
                {o.status === 'Delivered' && <button className="hh-btn hh-btn-sm" style={{background: '#fff', border: '1.5px solid #E8E9ED', color: '#1A1A2E', flex: 1}}>Reorder</button>}
              </div>
            </div>
          ))}
        </div>
      </div>
      <HHBottomNav active="orders" cartCount={3} />
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S29 Order Detail =====
const S29_OrderDetail = () => {
  const steps = [
    {label: 'Order Placed', date: '14 May, 11:30 AM', done: true},
    {label: 'Confirmed', date: '14 May, 12:15 PM', done: true},
    {label: 'Packed', date: '15 May, 9:00 AM', done: true},
    {label: 'Dispatched', date: '15 May, 2:00 PM', done: true},
    {label: 'Out for Delivery', date: 'Expected today by 7 PM', active: true},
    {label: 'Delivered', date: 'Tomorrow', upcoming: true},
  ];
  const items = [
    {name: 'Spiral Notebook A5 — 200 Pages', brand: 'Classmate', qty: 2, price: 170, img: 'NB A5', v: 'cream'},
    {name: 'Ball Pen Pack — Blue', brand: 'Reynolds', qty: 1, price: 140, img: 'PEN', v: 'navy'},
    {name: 'Geometry Box 9-pc', brand: 'Camlin', qty: 1, price: 220, img: 'GEOMETRY', v: 'cream'},
  ];
  return (
    <div className="hh-screen" data-screen-label="29 Order Detail" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div style={{flex: 1}}>
          <div style={{fontSize: 16, fontWeight: 600}}>Order #HH-028491</div>
          <div style={{fontSize: 11, color: '#9298A8'}}>Placed on 14 May 2026</div>
        </div>
        <div className="hh-iconbtn"><HHIcon name="share" size={20} /></div>
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
        {/* Status banner */}
        <div style={{padding: 14, borderRadius: 12, background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', color: '#fff'}}>
          <div style={{fontSize: 11, color: 'rgba(255,255,255,0.7)', textTransform: 'uppercase', letterSpacing: 0.6}}>Status</div>
          <div style={{fontSize: 18, fontWeight: 600, marginTop: 4}}>Out for Delivery</div>
          <div style={{fontSize: 12, color: 'rgba(255,255,255,0.85)', marginTop: 4}}>Arriving today by 7 PM · Riyaz Khan</div>
          <button className="hh-btn hh-btn-primary hh-btn-sm" style={{marginTop: 10}}>Track Live</button>
        </div>
        {/* Timeline */}
        <div className="hh-card" style={{padding: 16, marginTop: 12}}>
          <div style={{fontSize: 14, fontWeight: 600, marginBottom: 14}}>Order Timeline</div>
          {steps.map((s, i) => (
            <div key={s.label} style={{display: 'flex', gap: 12, position: 'relative'}}>
              <div style={{display: 'flex', flexDirection: 'column', alignItems: 'center'}}>
                <div style={{
                  width: 22, height: 22, borderRadius: '50%',
                  background: s.done ? '#1C2951' : s.active ? '#E8A020' : '#fff',
                  border: s.upcoming ? '2px solid #D0D2DA' : 'none',
                  display: 'grid', placeItems: 'center', position: 'relative', zIndex: 1
                }}>
                  {s.done && <HHIcon name="check" size={12} color="#fff" strokeWidth={3} />}
                  {s.active && <div style={{width: 8, height: 8, borderRadius: '50%', background: '#1A1A2E'}} />}
                </div>
                {i < steps.length - 1 && (
                  <div style={{width: 2, flex: 1, background: s.done ? '#1C2951' : '#E8E9ED', minHeight: 28, marginTop: -2}} />
                )}
              </div>
              <div style={{flex: 1, paddingBottom: 18}}>
                <div style={{fontSize: 13, fontWeight: s.active || s.done ? 600 : 500, color: s.upcoming ? '#9298A8' : '#1A1A2E'}}>{s.label}</div>
                <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>{s.date}</div>
              </div>
            </div>
          ))}
        </div>
        {/* Items */}
        <div className="hh-card" style={{padding: 16, marginTop: 12}}>
          <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 12}}>
            <div style={{fontSize: 14, fontWeight: 600}}>Items ({items.length})</div>
            <div style={{fontSize: 12, fontWeight: 500, color: '#E8A020'}}>Download Invoice</div>
          </div>
          {items.map((it, i) => (
            <div key={i} style={{display: 'flex', gap: 12, padding: '10px 0', borderBottom: i < items.length - 1 ? '1px solid #EFEEEA' : 'none'}}>
              <div className={`hh-prod ${it.v === 'cream' ? 'cream' : it.v === 'navy' ? 'navy' : ''}`} style={{width: 56, height: 56, borderRadius: 8, flexShrink: 0}}>
                <div className="hh-prod-label" style={{fontSize: 8}}>{it.img}</div>
              </div>
              <div style={{flex: 1, minWidth: 0}}>
                <div style={{fontSize: 10.5, color: '#9298A8', textTransform: 'uppercase'}}>{it.brand}</div>
                <div style={{fontSize: 13, fontWeight: 500, marginTop: 2}}>{it.name}</div>
                <div style={{fontSize: 11, color: '#4F5369', marginTop: 4, display: 'flex', justifyContent: 'space-between'}}>
                  <span>Qty: {it.qty}</span>
                  <span style={{fontWeight: 600, color: '#1A1A2E'}}>₹{it.price}</span>
                </div>
              </div>
            </div>
          ))}
        </div>
        {/* Address */}
        <div className="hh-card" style={{padding: 14, marginTop: 12}}>
          <div style={{fontSize: 11, fontWeight: 600, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.5}}>Delivering To</div>
          <div style={{fontSize: 13, fontWeight: 600, marginTop: 6}}>Salim Husain · +91 98765 43210</div>
          <div style={{fontSize: 12, color: '#4F5369', marginTop: 2}}>12, Limdi Falia, Near M.A. Art, Godhra – 389001</div>
        </div>
        {/* Payment */}
        <div className="hh-card" style={{padding: 14, marginTop: 12}}>
          <div style={{fontSize: 14, fontWeight: 600, marginBottom: 8}}>Payment Details</div>
          {[['Subtotal', '₹625'], ['Delivery', '₹40'], ['Coupon (BACK20)', '− ₹50', '#2D9B4E'], ['Total Paid', '₹615']].map(([k, v, c], i, arr) => (
            <div key={k} style={{display: 'flex', justifyContent: 'space-between', padding: '4px 0', fontSize: 12.5, fontWeight: i === arr.length - 1 ? 600 : 400, color: '#4F5369', borderTop: i === arr.length - 1 ? '1px solid #E8E9ED' : 'none', marginTop: i === arr.length - 1 ? 6 : 0, paddingTop: i === arr.length - 1 ? 10 : 4}}>
              <span>{k}</span><span style={{color: c || (i === arr.length - 1 ? '#1A1A2E' : '#1A1A2E'), fontWeight: i === arr.length - 1 ? 700 : 500}}>{v}</span>
            </div>
          ))}
          <div style={{display: 'flex', alignItems: 'center', gap: 6, marginTop: 8, padding: '6px 10px', background: '#F5F3EF', borderRadius: 8, fontSize: 11, color: '#1A1A2E', fontWeight: 500}}>
            <HHIcon name="lock" size={12} /> Paid via UPI · PhonePe
          </div>
        </div>
      </div>
      <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED', display: 'flex', gap: 10}}>
        <button className="hh-btn hh-btn-secondary" style={{flex: 1}}>Cancel Order</button>
        <button className="hh-btn hh-btn-primary" style={{flex: 1}}>Need Help?</button>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S30 Order Tracking =====
const S30_Tracking = () => {
  const steps = [
    {label: 'Order Placed', date: '14 May, 11:30 AM', done: true},
    {label: 'Order Confirmed', date: '14 May, 12:15 PM', done: true},
    {label: 'Packed', date: '15 May, 9:00 AM', done: true},
    {label: 'Dispatched', date: '15 May, 2:00 PM', done: true},
    {label: 'Out for Delivery', date: 'Expected by 7 PM today', active: true},
    {label: 'Delivered', date: 'Pending', upcoming: true},
  ];
  return (
    <div className="hh-screen" data-screen-label="30 Order Tracking" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div style={{flex: 1}}>
          <div style={{fontSize: 16, fontWeight: 600}}>Track Shipment</div>
        </div>
        <div style={{fontSize: 11, color: '#9298A8', fontFamily: 'JetBrains Mono'}}>#HH-028491</div>
      </div>
      <div style={{flex: 1, overflowY: 'auto'}}>
        {/* ETA header */}
        <div style={{background: '#fff', padding: '24px 16px', textAlign: 'center', borderBottom: '1px solid #E8E9ED'}}>
          <div style={{fontSize: 11, color: '#9298A8', textTransform: 'uppercase', letterSpacing: 0.6}}>Arriving</div>
          <div style={{fontSize: 22, fontWeight: 600, marginTop: 6, letterSpacing: -0.4}}>Today by 7 PM</div>
          <div style={{display: 'inline-flex', alignItems: 'center', gap: 6, marginTop: 8, padding: '6px 12px', background: '#F5F3EF', borderRadius: 100, fontSize: 12, fontWeight: 500}}>
            <HHIcon name="pin" size={14} color="#E8A020" /> Godhra – 389001
          </div>
        </div>
        {/* Map preview */}
        <div style={{height: 160, background: '#DBE2EA', position: 'relative', margin: 16, borderRadius: 12, overflow: 'hidden'}}>
          <svg style={{position: 'absolute', inset: 0, width: '100%', height: '100%'}} viewBox="0 0 400 200" preserveAspectRatio="xMidYMid slice">
            <pattern id="trackmap" width="32" height="32" patternUnits="userSpaceOnUse">
              <path d="M32 0H0V32" fill="none" stroke="rgba(28,41,81,0.08)" strokeWidth="1" />
            </pattern>
            <rect width="400" height="200" fill="url(#trackmap)" />
            <path d="M50 160 C100 80, 200 80, 280 100" stroke="#E8A020" strokeWidth="3" strokeDasharray="6 4" fill="none" />
          </svg>
          <div style={{position: 'absolute', left: '12%', bottom: '20%', color: '#2D9B4E'}}><HHIcon name="truck" size={26} color="#2D9B4E" fill="#2D9B4E" strokeWidth={1.5} /></div>
          <div style={{position: 'absolute', right: '24%', top: '40%', color: '#E63946'}}><HHIcon name="pin" size={28} color="#E63946" fill="#E63946" /></div>
          <div style={{position: 'absolute', bottom: 12, left: 12, padding: '6px 12px', background: '#fff', borderRadius: 100, boxShadow: 'var(--hh-sh-1)', fontSize: 11, fontWeight: 600, color: '#1C2951'}}>2.3 km away</div>
        </div>
        {/* Agent card */}
        <div className="hh-card" style={{margin: '0 16px', padding: 14, display: 'flex', alignItems: 'center', gap: 12}}>
          <div style={{width: 48, height: 48, borderRadius: '50%', background: '#1C2951', color: '#E8A020', display: 'grid', placeItems: 'center', fontSize: 16, fontWeight: 600}}>RK</div>
          <div style={{flex: 1}}>
            <div style={{fontSize: 13, fontWeight: 600}}>Riyaz Khan</div>
            <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>Delivery Agent · 4.9 ★</div>
          </div>
          <button style={{width: 40, height: 40, borderRadius: '50%', background: '#E8A020', border: 'none', display: 'grid', placeItems: 'center', color: '#1A1A2E'}}><HHIcon name="phone" size={18} /></button>
          <button style={{width: 40, height: 40, borderRadius: '50%', background: '#1C2951', border: 'none', display: 'grid', placeItems: 'center', color: '#fff'}}><HHIcon name="chat" size={18} color="#fff" /></button>
        </div>
        {/* Stepper */}
        <div className="hh-card" style={{margin: '12px 16px', padding: 16}}>
          <div style={{fontSize: 14, fontWeight: 600, marginBottom: 14}}>Tracking Progress</div>
          {steps.map((s, i) => (
            <div key={s.label} style={{display: 'flex', gap: 12, position: 'relative'}}>
              <div style={{display: 'flex', flexDirection: 'column', alignItems: 'center'}}>
                <div style={{
                  width: 22, height: 22, borderRadius: '50%',
                  background: s.done ? '#1C2951' : s.active ? '#E8A020' : '#fff',
                  border: s.upcoming ? '2px solid #D0D2DA' : 'none',
                  display: 'grid', placeItems: 'center', boxShadow: s.active ? '0 0 0 6px rgba(232,160,32,0.2)' : 'none'
                }}>
                  {s.done && <HHIcon name="check" size={12} color="#fff" strokeWidth={3} />}
                  {s.active && <div style={{width: 8, height: 8, borderRadius: '50%', background: '#1A1A2E'}} />}
                </div>
                {i < steps.length - 1 && (
                  <div style={{width: 2, flex: 1, background: s.done ? '#1C2951' : '#E8E9ED', minHeight: 26, marginTop: 2, ...(s.active ? {background: 'repeating-linear-gradient(to bottom, #E8A020 0 4px, transparent 4px 8px)'} : {})}} />
                )}
              </div>
              <div style={{flex: 1, paddingBottom: 18}}>
                <div style={{fontSize: 13, fontWeight: s.active || s.done ? 600 : 500, color: s.upcoming ? '#9298A8' : '#1A1A2E'}}>{s.label}</div>
                <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>{s.date}</div>
              </div>
            </div>
          ))}
          <div style={{height: 1, background: '#E8E9ED', margin: '8px 0 12px'}} />
          <div style={{display: 'flex', justifyContent: 'space-between', fontSize: 12, color: '#4F5369'}}>
            <div>AWB: <span style={{fontFamily: 'JetBrains Mono', fontWeight: 500}}>SR8290183928</span></div>
            <div style={{color: '#E8A020', fontWeight: 600}}>Track on Shiprocket ↗</div>
          </div>
        </div>
        <div className="hh-section-h"><h3 style={{fontSize: 14}}>Items in this Order</h3></div>
        <div className="hh-hscroll" style={{paddingBottom: 16}}>
          {['NB A5', 'PEN', 'GEOMETRY', 'DRAW'].map((l, i) => (
            <div key={i} className={`hh-prod ${i % 2 === 0 ? 'cream' : i === 1 ? 'navy' : ''}`} style={{width: 80, height: 80, borderRadius: 10, flexShrink: 0}}>
              <div className="hh-prod-label" style={{fontSize: 8}}>{l}</div>
            </div>
          ))}
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S31 Return Request =====
const S31_Return = () => (
  <div className="hh-screen" data-screen-label="31 Return" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div className="hh-appbar-title">Request Return</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
      <div style={{padding: 12, background: '#FFF7E5', borderRadius: 10, border: '1px solid rgba(232,160,32,0.3)', display: 'flex', gap: 10, alignItems: 'flex-start', marginBottom: 16}}>
        <HHIcon name="info" size={18} color="#E8A020" />
        <div style={{fontSize: 12, color: '#1A1A2E', lineHeight: 1.5}}>You can request a return within <strong>7 days</strong> of delivery. The item must be unused and in original packaging.</div>
      </div>
      <div style={{fontSize: 14, fontWeight: 600, marginBottom: 10}}>Select Items to Return</div>
      <div style={{display: 'flex', flexDirection: 'column', gap: 8}}>
        {[
          {name: 'Spiral Notebook A5', brand: 'Classmate', qty: 2, price: 170, img: 'NB A5', v: 'cream', selected: true},
          {name: 'Ball Pen Pack — Blue', brand: 'Reynolds', qty: 1, price: 140, img: 'PEN', v: 'navy'},
          {name: 'Geometry Box 9-pc', brand: 'Camlin', qty: 1, price: 220, img: 'GEOMETRY', v: 'cream'},
        ].map((it, i) => (
          <div key={i} className="hh-card" style={{padding: 12, display: 'flex', gap: 12, alignItems: 'center'}}>
            <div style={{width: 20, height: 20, borderRadius: 4, border: `1.5px solid ${it.selected ? '#1C2951' : '#D0D2DA'}`, background: it.selected ? '#1C2951' : '#fff', display: 'grid', placeItems: 'center'}}>
              {it.selected && <HHIcon name="check" size={12} color="#fff" strokeWidth={2.5} />}
            </div>
            <div className={`hh-prod ${it.v === 'cream' ? 'cream' : 'navy'}`} style={{width: 48, height: 48, borderRadius: 8}}>
              <div className="hh-prod-label" style={{fontSize: 7}}>{it.img}</div>
            </div>
            <div style={{flex: 1}}>
              <div style={{fontSize: 12, fontWeight: 500}}>{it.name}</div>
              <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>Qty: {it.qty} · ₹{it.price}</div>
            </div>
          </div>
        ))}
      </div>
      <div style={{fontSize: 14, fontWeight: 600, margin: '20px 0 8px'}}>Reason for Return</div>
      <div style={{padding: '14px 14px', background: '#fff', borderRadius: 10, border: '1.5px solid #E8E9ED', display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
        <div style={{fontSize: 13, color: '#1A1A2E'}}>Damaged on arrival</div>
        <HHIcon name="chevronDown" size={16} color="#9298A8" />
      </div>
      <div style={{fontSize: 14, fontWeight: 600, margin: '20px 0 8px'}}>Additional Notes</div>
      <textarea className="hh-input" style={{height: 80, padding: 12, resize: 'none', fontFamily: 'Poppins', lineHeight: 1.5}} placeholder="Tell us what happened..." defaultValue="The notebook cover was bent and the spiral was damaged when I opened the package." />
      <div style={{fontSize: 14, fontWeight: 600, margin: '20px 0 8px'}}>Upload Photos (Optional)</div>
      <div style={{display: 'flex', gap: 8}}>
        {[0,1,2,3].map(i => (
          <div key={i} style={{width: 64, height: 64, borderRadius: 10, border: '1.5px dashed #D0D2DA', background: i < 2 ? '#1C2951' : '#fff', display: 'grid', placeItems: 'center', color: i < 2 ? '#E8A020' : '#9298A8', position: 'relative'}}>
            {i < 2 ? <HHIcon name="image" size={20} color="#E8A020" /> : <HHIcon name="plus" size={18} />}
          </div>
        ))}
      </div>
    </div>
    <div style={{padding: '12px 16px', background: '#fff', borderTop: '1px solid #E8E9ED'}}>
      <button className="hh-btn hh-btn-primary full">Submit Return Request</button>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S32 Cancel Order Modal =====
const S32_CancelModal = () => (
  <div className="hh-screen" data-screen-label="32 Cancel Modal" style={{background: 'rgba(10,14,28,0.5)', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end'}}>
    <HHStatusBar dark />
    <div style={{position: 'absolute', inset: 0, background: 'rgba(10,14,28,0.55)'}} />
    <div style={{position: 'relative', background: '#fff', borderTopLeftRadius: 24, borderTopRightRadius: 24, padding: '12px 16px 24px'}}>
      <div style={{width: 36, height: 4, borderRadius: 100, background: '#D0D2DA', alignSelf: 'center', margin: '0 auto 16px'}} />
      <div style={{textAlign: 'center', paddingBottom: 16, borderBottom: '1px solid #E8E9ED'}}>
        <div style={{width: 56, height: 56, borderRadius: '50%', background: '#FFE5E7', display: 'grid', placeItems: 'center', margin: '0 auto', color: '#E63946'}}>
          <HHIcon name="alert" size={28} color="#E63946" />
        </div>
        <h2 style={{fontSize: 20, fontWeight: 600, margin: '12px 0 4px', letterSpacing: -0.3}}>Cancel Order?</h2>
        <p style={{fontSize: 13, color: '#4F5369', margin: 0}}>This action cannot be undone.</p>
      </div>
      <div className="hh-card" style={{padding: 12, marginTop: 16, display: 'flex', gap: 12, alignItems: 'center', boxShadow: 'none', background: '#F5F3EF'}}>
        <div className="hh-prod cream" style={{width: 48, height: 48, borderRadius: 8}}>
          <div className="hh-prod-label" style={{fontSize: 7}}>NB A5</div>
        </div>
        <div style={{flex: 1}}>
          <div style={{fontSize: 11, color: '#9298A8'}}>Order #HH-028491</div>
          <div style={{fontSize: 13, fontWeight: 500, marginTop: 2}}>4 items · ₹615</div>
        </div>
      </div>
      <div style={{fontSize: 13, fontWeight: 600, marginTop: 16, marginBottom: 8}}>Why are you cancelling?</div>
      <div style={{padding: '12px 14px', background: '#fff', borderRadius: 10, border: '1.5px solid #E8E9ED', display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
        <div style={{fontSize: 13, color: '#1A1A2E'}}>Ordered by mistake</div>
        <HHIcon name="chevronDown" size={16} color="#9298A8" />
      </div>
      <button className="hh-btn full" style={{background: '#E63946', color: '#fff', marginTop: 20}}>Confirm Cancellation</button>
      <button className="hh-btn hh-btn-ghost full" style={{marginTop: 4, color: '#1C2951'}}>Keep Order</button>
    </div>
    <div className="hh-home-indicator light" />
  </div>
);

Object.assign(window, { S28_MyOrders, S29_OrderDetail, S30_Tracking, S31_Return, S32_CancelModal });
