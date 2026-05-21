/* eslint-disable */
// Huseni Hub — Home & Discovery (S08-S14)

// ===== S08 Home =====
const S08_Home = () => {
  const categories = [
    {icon: 'notebook', label: 'School', tint: 'cream'},
    {icon: 'paper', label: 'Office', tint: 'sky'},
    {icon: 'pen', label: 'Pens & Pencils', tint: 'mint'},
    {icon: 'palette', label: 'Art & Craft', tint: 'rose'},
    {icon: 'cpu', label: 'Computer', tint: 'lilac'},
    {icon: 'diary', label: 'Diaries', tint: 'peach'},
    {icon: 'gift', label: 'Gifting', tint: 'sand'},
    {icon: 'boxes', label: 'Bulk', tint: 'sage'},
  ];
  const banners = [
    {title: 'Back to School', off: 'Up to 30% Off', bg: '#1C2951', tColor: '#E8A020', tag: 'STUDENT SALE'},
    {title: 'Classmate Pro', off: 'New Premium Notebook Line', bg: '#F5EBD8', tColor: '#1C2951', tag: 'NEW'},
    {title: 'Bulk Orders', off: 'Special Pricing for Schools & Offices', bg: '#2D4070', tColor: '#fff', tag: 'INSTITUTIONAL'},
  ];
  return (
    <div className="hh-screen" data-screen-label="08 Home" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      {/* Top bar */}
      <div style={{height: 64, padding: '0 16px', background: '#fff', borderBottom: '1px solid #E8E9ED', display: 'flex', alignItems: 'center', gap: 10}}>
        <div style={{width: 32, height: 32, borderRadius: 8, background: '#1C2951', color: '#E8A020', display: 'grid', placeItems: 'center', fontWeight: 700, fontSize: 17}}>H</div>
        <div style={{fontWeight: 600, fontSize: 16, color: '#1C2951', letterSpacing: -0.3}}>Huseni Hub</div>
        <div style={{flex: 1}} />
        <div style={{display: 'flex', alignItems: 'center', gap: 6, padding: '6px 12px', background: '#EBF0FF', borderRadius: 100, fontSize: 11.5, fontWeight: 500, color: '#1C2951'}}>
          <HHIcon name="pin" size={13} color="#1C2951" /> Godhra <HHIcon name="chevronDown" size={12} color="#1C2951" />
        </div>
        <div className="hh-iconbtn"><HHIcon name="bell" size={20} /></div>
        <div className="hh-iconbtn" style={{position: 'relative'}}>
          <HHIcon name="cart" size={20} />
          <span style={{position: 'absolute', top: 2, right: 2, background: '#E63946', color: '#fff', fontSize: 9, fontWeight: 700, borderRadius: 100, minWidth: 16, height: 16, display: 'grid', placeItems: 'center', padding: '0 4px'}}>3</span>
        </div>
      </div>
      <div style={{flex: 1, overflowY: 'auto'}}>
        {/* Hero banner */}
        <div style={{margin: '16px 16px 0', borderRadius: 16, height: 152, background: banners[0].bg, position: 'relative', overflow: 'hidden', display: 'flex'}}>
          <div style={{flex: 1, padding: 20, display: 'flex', flexDirection: 'column', justifyContent: 'center'}}>
            <div style={{fontSize: 10, fontWeight: 600, color: 'rgba(255,255,255,0.65)', letterSpacing: 1, marginBottom: 6}}>{banners[0].tag}</div>
            <div style={{fontSize: 22, fontWeight: 600, color: '#fff', letterSpacing: -0.5, lineHeight: 1.15}}>{banners[0].title}</div>
            <div style={{fontSize: 14, color: banners[0].tColor, fontWeight: 600, marginTop: 4}}>{banners[0].off}</div>
            <button className="hh-btn hh-btn-primary hh-btn-sm" style={{marginTop: 12, alignSelf: 'flex-start'}}>Shop Now →</button>
          </div>
          <div style={{width: 140, position: 'relative'}}>
            <div className="hh-prod cream" style={{position: 'absolute', inset: 16, borderRadius: 12, width: 'auto', height: 'auto'}}>
              <div className="hh-prod-label">NOTEBOOK STACK</div>
            </div>
          </div>
          {/* Dots */}
          <div style={{position: 'absolute', bottom: 10, left: '50%', transform: 'translateX(-50%)', display: 'flex', gap: 4}}>
            {banners.map((_, i) => (
              <div key={i} style={{width: i === 0 ? 16 : 5, height: 5, borderRadius: 100, background: i === 0 ? '#E8A020' : 'rgba(255,255,255,0.4)'}} />
            ))}
          </div>
        </div>
        {/* Categories */}
        <div className="hh-section-h">
          <h3>Shop by Category</h3><a>See All →</a>
        </div>
        <div className="hh-hscroll" style={{paddingBottom: 4}}>
          {categories.map(c => <HHCatChip key={c.label} {...c} />)}
        </div>
        {/* Best Sellers */}
        <div className="hh-section-h">
          <h3>Best Sellers</h3><a>View All →</a>
        </div>
        <div className="hh-hscroll">
          <div style={{minWidth: 160}}><HHProductCard imgLabel="SPIRAL · A5" brand="Classmate" name="Spiral Notebook A5 — 200 Pages" badge={{el: <span className="hh-chip gold" style={{height: 22, fontSize: 10, padding: '0 8px'}}>30% OFF</span>}} /></div>
          <div style={{minWidth: 160}}><HHProductCard imgLabel="BALL PEN" imgVariant="navy" brand="Reynolds" name="045 Fine Carbure Pen — Pack of 10" price="₹140" mrp="₹200" off="30%" rating="4.5" /></div>
          <div style={{minWidth: 160}}><HHProductCard imgLabel="GEOMETRY" imgVariant="cream" brand="Camlin" name="Geometry Box Premium Set" price="₹260" mrp="₹320" off="18%" rating="4.4" /></div>
          <div style={{minWidth: 160}}><HHProductCard imgLabel="STAPLER" brand="Kangaro" name="HD-10 Mini Stapler with Pins" price="₹85" mrp="₹110" rating="4.1" /></div>
        </div>
        {/* New Arrivals */}
        <div className="hh-section-h">
          <h3>New Arrivals ✨</h3><a>View All →</a>
        </div>
        <div className="hh-hscroll">
          <div style={{minWidth: 160}}><HHProductCard imgLabel="SKETCH SET" imgVariant="navy" brand="Faber-Castell" name="48 Sketch Pens Premium Set" price="₹480" mrp="₹560" off="14%" rating="4.7" badge={{el: <span className="hh-chip" style={{height: 22, fontSize: 10, padding: '0 8px', background: '#1C2951', color: '#fff'}}>NEW</span>}} /></div>
          <div style={{minWidth: 160}}><HHProductCard imgLabel="A4 PAPER" brand="JK Easy Copier" name="A4 Copier Paper Ream — 500 Sheets" price="₹290" mrp="₹350" rating="4.6" /></div>
          <div style={{minWidth: 160}}><HHProductCard imgLabel="DIARY 2026" imgVariant="cream" brand="Nightingale" name="2026 Executive Diary B5" price="₹420" mrp="₹500" rating="4.3" /></div>
        </div>
        {/* Bulk banner */}
        <div style={{margin: '20px 16px 0', borderRadius: 16, padding: 20, background: 'linear-gradient(135deg, #1C2951 0%, #2D4070 100%)', display: 'flex', position: 'relative', overflow: 'hidden'}}>
          <div style={{flex: 1, paddingRight: 12}}>
            <div style={{fontSize: 15, fontWeight: 600, color: '#fff', lineHeight: 1.25}}>Bulk Orders for Schools &amp; Offices</div>
            <div style={{fontSize: 12, color: 'rgba(255,255,255,0.7)', marginTop: 4, marginBottom: 8}}>Special pricing on orders over ₹2,000</div>
            <div style={{fontSize: 13, fontWeight: 600, color: '#E8A020'}}>Enquire Now →</div>
          </div>
          <div className="hh-prod" style={{width: 80, height: 80, borderRadius: 10}}>
            <div className="hh-prod-label">PAPER REAMS</div>
          </div>
        </div>
        {/* Special Offers Grid */}
        <div className="hh-section-h"><h3>Special Offers</h3><a>See All →</a></div>
        <div style={{padding: '0 16px', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, paddingBottom: 16}}>
          <HHProductCard imgLabel="ART KIT" imgVariant="cream" brand="Camel" name="Watercolour Kit 12 Shades" price="₹180" mrp="₹250" off="28%" rating="4.5" />
          <HHProductCard imgLabel="HIGHLIGHTER" brand="Faber-Castell" name="Textliner Pack of 6 Colours" price="₹95" mrp="₹120" off="20%" rating="4.4" />
        </div>
      </div>
      <HHBottomNav active="home" cartCount={3} />
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S09 Search (full-screen overlay) =====
const S09_Search = () => {
  const recent = ['Classmate notebook', 'Geometry box', 'A4 paper', 'Stapler'];
  const trending = ['Classmate Notebook', 'Geometry Box', 'A4 Paper', 'Stapler', 'Sketch Pens', 'Registers', 'Ball Pen Set', 'Copier Paper'];
  const cats = [
    {icon: 'notebook', label: 'School', tint: 'cream'},
    {icon: 'paper', label: 'Office', tint: 'sky'},
    {icon: 'palette', label: 'Art', tint: 'rose'},
    {icon: 'pen', label: 'Writing', tint: 'mint'},
  ];
  return (
    <div className="hh-screen" data-screen-label="09 Search" style={{background: '#F5F3EF'}}>
      <HHStatusBar />
      <div style={{height: 64, padding: '12px 16px', background: '#fff', borderBottom: '1px solid #E8E9ED', display: 'flex', alignItems: 'center', gap: 10}}>
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div style={{flex: 1, height: 44, background: '#fff', border: '1.5px solid #1C2951', borderRadius: 10, display: 'flex', alignItems: 'center', padding: '0 12px', gap: 8}}>
          <HHIcon name="search" size={18} color="#9298A8" />
          <input className="hh-input" placeholder="Search notebooks, pens, paper..." style={{border: 'none', height: 'auto', padding: 0, background: 'transparent', fontSize: 15}} />
          <HHIcon name="close" size={16} color="#9298A8" />
        </div>
      </div>
      <div style={{padding: '0 16px', flex: 1, overflowY: 'auto'}}>
        <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', padding: '20px 0 10px'}}>
          <div style={{fontSize: 13, fontWeight: 600, color: '#4F5369'}}>Recent Searches</div>
          <div style={{fontSize: 12, fontWeight: 500, color: '#E8A020'}}>Clear All</div>
        </div>
        <div style={{display: 'flex', flexWrap: 'wrap', gap: 8}}>
          {recent.map(r => (
            <div key={r} className="hh-chip outline" style={{height: 30}}>
              <HHIcon name="refresh" size={12} color="#9298A8" />{r} <span style={{color: '#9298A8', fontSize: 14, marginLeft: 2}}>×</span>
            </div>
          ))}
        </div>
        <div style={{padding: '24px 0 10px', fontSize: 13, fontWeight: 600, color: '#4F5369'}}>Trending Now 🔥</div>
        <div style={{display: 'flex', flexWrap: 'wrap', gap: 8}}>
          {trending.map(t => (
            <div key={t} className="hh-chip outline" style={{height: 30}}>
              <HHIcon name="flame" size={12} color="#E8A020" />{t}
            </div>
          ))}
        </div>
        <div style={{padding: '24px 0 10px', fontSize: 13, fontWeight: 600, color: '#4F5369'}}>Popular Categories</div>
        <div style={{display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 12, paddingBottom: 16}}>
          {cats.map(c => <HHCatChip key={c.label} {...c} size={60} />)}
        </div>
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S10 Search Results =====
const S10_SearchResults = () => (
  <div className="hh-screen" data-screen-label="10 Search Results" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div style={{padding: '8px 16px', background: '#fff', borderBottom: '1px solid #E8E9ED', display: 'flex', alignItems: 'center', gap: 8}}>
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div style={{flex: 1, height: 40, background: '#F5F3EF', borderRadius: 10, display: 'flex', alignItems: 'center', padding: '0 12px', gap: 8, border: '1px solid #E8E9ED'}}>
        <HHIcon name="search" size={16} color="#9298A8" />
        <div style={{fontSize: 14, fontWeight: 500, color: '#1A1A2E'}}>geometry box</div>
      </div>
      <div className="hh-iconbtn"><HHIcon name="sliders" size={20} /></div>
    </div>
    <div style={{padding: '12px 16px 4px', display: 'flex', justifyContent: 'space-between', alignItems: 'center'}}>
      <div style={{fontSize: 13, color: '#4F5369'}}><span style={{fontWeight: 600, color: '#1A1A2E'}}>24</span> results for 'geometry box'</div>
      <div style={{fontSize: 13, fontWeight: 500, color: '#1C2951', display: 'flex', alignItems: 'center', gap: 4}}>
        Sort: Relevance <HHIcon name="chevronDown" size={14} />
      </div>
    </div>
    <div className="hh-hscroll" style={{padding: '8px 16px', gap: 8}}>
      <div className="hh-chip active">School Stationery <span style={{marginLeft: 2}}>×</span></div>
      <div className="hh-chip active">₹0–₹500 <span style={{marginLeft: 2}}>×</span></div>
      <div className="hh-chip outline"><HHIcon name="filter" size={12} /> More Filters</div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: '8px 16px 16px'}}>
      <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
        <HHProductCard imgLabel="GEOMETRY · COMPACT" imgVariant="cream" brand="Camlin" name="Kokuyo Geometry Box — 9 Pieces" price="₹220" mrp="₹280" off="21%" rating="4.4" />
        <HHProductCard imgLabel="GEOMETRY · STD" brand="Natraj" name="Geometry Box Standard 10 pcs" price="₹165" mrp="₹220" off="25%" rating="4.2" />
        <HHProductCard imgLabel="GEOMETRY · KIDS" imgVariant="navy" brand="Doms" name="Kids Geometry Box Frozen" price="₹140" mrp="₹180" off="22%" rating="4.0" />
        <HHProductCard imgLabel="GEOMETRY · PRO" imgVariant="cream" brand="Camlin" name="Pro-Circle Geometry Set" price="₹310" mrp="₹380" off="18%" rating="4.6" />
        <HHProductCard imgLabel="COMPASS" brand="Maped" name="Stop System Compass Set" price="₹260" mrp="₹320" rating="4.3" />
        <HHProductCard imgLabel="GEOMETRY · MINI" imgVariant="cream" brand="Apsara" name="Mini Geometry Box Travel" price="₹90" mrp="₹120" rating="4.1" />
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S11 Filter Bottom Sheet =====
const S11_Filter = () => (
  <div className="hh-screen" data-screen-label="11 Filter Sheet" style={{background: 'rgba(0,0,0,0.5)', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end'}}>
    <HHStatusBar dark />
    {/* Background blur of results */}
    <div style={{position: 'absolute', inset: 0, background: '#1A1A2E', opacity: 0.5}} />
    <div style={{position: 'relative', background: '#fff', borderTopLeftRadius: 24, borderTopRightRadius: 24, padding: '12px 16px 24px', maxHeight: '78%', display: 'flex', flexDirection: 'column'}}>
      <div style={{width: 36, height: 4, borderRadius: 100, background: '#D0D2DA', alignSelf: 'center', marginBottom: 16}} />
      <div style={{display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16}}>
        <div style={{fontSize: 18, fontWeight: 600}}>Filters</div>
        <div style={{fontSize: 14, fontWeight: 500, color: '#E8A020'}}>Reset All</div>
      </div>
      <div style={{flex: 1, overflowY: 'auto'}}>
        <div style={{fontSize: 14, fontWeight: 600, marginBottom: 12}}>Category</div>
        <div style={{display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 24}}>
          <div className="hh-chip active">School Stationery</div>
          <div className="hh-chip outline">Office Supplies</div>
          <div className="hh-chip outline">Paper Products</div>
          <div className="hh-chip active">Art &amp; Craft</div>
          <div className="hh-chip outline">Books &amp; Diaries</div>
          <div className="hh-chip outline">Gift &amp; Packaging</div>
        </div>
        <div style={{display: 'flex', justifyContent: 'space-between', marginBottom: 8}}>
          <div style={{fontSize: 14, fontWeight: 600}}>Price Range</div>
          <div className="hh-chip gold" style={{height: 26, fontSize: 11, padding: '0 10px'}}>₹100 – ₹800</div>
        </div>
        <div style={{position: 'relative', height: 30, marginBottom: 24, padding: '0 10px'}}>
          <div style={{position: 'absolute', left: 10, right: 10, top: 13, height: 4, background: '#E8E9ED', borderRadius: 100}} />
          <div style={{position: 'absolute', left: '15%', right: '30%', top: 13, height: 4, background: '#E8A020', borderRadius: 100}} />
          <div style={{position: 'absolute', left: '15%', top: 5, width: 20, height: 20, borderRadius: '50%', background: '#E8A020', border: '2px solid #1C2951', boxShadow: 'var(--hh-sh-1)'}} />
          <div style={{position: 'absolute', left: '70%', top: 5, width: 20, height: 20, borderRadius: '50%', background: '#E8A020', border: '2px solid #1C2951', boxShadow: 'var(--hh-sh-1)'}} />
          <div style={{position: 'absolute', left: 0, top: 28, fontSize: 11, color: '#4F5369'}}>₹0</div>
          <div style={{position: 'absolute', right: 0, top: 28, fontSize: 11, color: '#4F5369'}}>₹5,000</div>
        </div>
        <div style={{fontSize: 14, fontWeight: 600, marginBottom: 8, marginTop: 24}}>Brand</div>
        {['Classmate', 'Camlin', 'Reynolds', 'Faber-Castell'].map(b => (
          <div key={b} style={{display: 'flex', alignItems: 'center', gap: 12, padding: '10px 0'}}>
            <div style={{width: 18, height: 18, borderRadius: 4, border: `1.5px solid ${b === 'Classmate' || b === 'Reynolds' ? '#1C2951' : '#D0D2DA'}`, background: b === 'Classmate' || b === 'Reynolds' ? '#1C2951' : '#fff', display: 'grid', placeItems: 'center'}}>
              {(b === 'Classmate' || b === 'Reynolds') && <HHIcon name="check" size={12} color="#fff" strokeWidth={2.5} />}
            </div>
            <div style={{fontSize: 14}}>{b}</div>
          </div>
        ))}
        <div style={{fontSize: 13, fontWeight: 500, color: '#E8A020', marginTop: 4}}>See more →</div>
        <div style={{fontSize: 14, fontWeight: 600, marginBottom: 8, marginTop: 24}}>Rating</div>
        <div style={{display: 'flex', gap: 8, marginBottom: 16}}>
          <div className="hh-chip outline">4★ &amp; above</div>
          <div className="hh-chip outline">3★ &amp; above</div>
          <div className="hh-chip outline">All</div>
        </div>
      </div>
      <button className="hh-btn hh-btn-primary full" style={{marginTop: 12}}>Show 24 Results</button>
    </div>
    <div className="hh-home-indicator light" />
  </div>
);

// ===== S12 Categories =====
const S12_Categories = () => {
  const cats = [
    {label: 'School Stationery', count: 247, icon: 'notebook', bg: '#F5EBD8'},
    {label: 'Office Supplies', count: 158, icon: 'paper', bg: '#E2ECF5'},
    {label: 'Paper Products', count: 86, icon: 'paper', bg: '#FAFAF8'},
    {label: 'Art & Craft', count: 124, icon: 'palette', bg: '#F2E2E5'},
    {label: 'Computer Accessories', count: 64, icon: 'cpu', bg: '#EAE6F2'},
    {label: 'Books & Diaries', count: 92, icon: 'diary', bg: '#F5E6DC'},
    {label: 'Gift & Packaging', count: 48, icon: 'gift', bg: '#E4F2EB'},
    {label: 'Bulk / Wholesale', count: 36, icon: 'boxes', bg: '#1C2951', dark: true},
  ];
  return (
    <div className="hh-screen" data-screen-label="12 Categories" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">Categories</div>
        <div className="hh-iconbtn"><HHIcon name="search" /></div>
      </div>
      <div style={{flex: 1, overflowY: 'auto', padding: 16}}>
        <div style={{fontSize: 13, fontWeight: 500, color: '#4F5369', marginBottom: 12}}>Shop across {cats.length} categories</div>
        <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
          {cats.map(c => (
            <div key={c.label} className="hh-card" style={{overflow: 'hidden', display: 'flex', flexDirection: 'column'}}>
              <div style={{height: 96, background: c.bg, display: 'grid', placeItems: 'center', color: c.dark ? '#E8A020' : '#1C2951', position: 'relative'}}>
                <HHIcon name={c.icon} size={42} strokeWidth={1.5} />
                {c.dark && <div style={{position: 'absolute', top: 8, right: 8, fontSize: 9, fontWeight: 700, color: '#E8A020', letterSpacing: 0.5}}>SAVE 10%</div>}
              </div>
              <div style={{padding: '10px 12px 12px'}}>
                <div style={{fontSize: 13, fontWeight: 600, color: '#1A1A2E', lineHeight: 1.2}}>{c.label}</div>
                <div style={{fontSize: 11, color: '#9298A8', marginTop: 2}}>{c.count} products</div>
              </div>
            </div>
          ))}
        </div>
      </div>
      <HHBottomNav active="categories" cartCount={3} />
      <div className="hh-home-indicator" />
    </div>
  );
};

// ===== S13 Sub-Category =====
const S13_SubCategory = () => (
  <div className="hh-screen" data-screen-label="13 Sub-Category" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
    <HHStatusBar />
    <div className="hh-appbar">
      <div className="hh-iconbtn"><HHIcon name="back" /></div>
      <div style={{flex: 1, fontSize: 14, fontWeight: 500, color: '#1A1A2E'}}>School Stationery</div>
      <div className="hh-iconbtn"><HHIcon name="search" /></div>
      <div className="hh-iconbtn"><HHIcon name="sliders" /></div>
    </div>
    <div style={{background: '#fff', borderBottom: '1px solid #E8E9ED', padding: '12px 0'}}>
      <HHPillTabs items={['All', 'Notebooks', 'Pens', 'Pencils', 'Erasers', 'Geometry']} active="Notebooks" />
    </div>
    <div style={{padding: '12px 16px 4px', display: 'flex', justifyContent: 'space-between'}}>
      <div style={{fontSize: 13, color: '#4F5369'}}><span style={{fontWeight: 600}}>78</span> Notebooks</div>
      <div style={{fontSize: 13, fontWeight: 500, color: '#1C2951', display: 'flex', alignItems: 'center', gap: 4}}>Sort <HHIcon name="chevronDown" size={14} /></div>
    </div>
    <div style={{flex: 1, overflowY: 'auto', padding: '8px 16px 16px'}}>
      <div style={{display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12}}>
        <HHProductCard imgLabel="SPIRAL · A5" imgVariant="cream" brand="Classmate" name="Spiral Notebook A5 200 Pages" badge={{el: <span style={{padding: '3px 7px', borderRadius: 100, background: '#E8A020', color: '#1A1A2E', fontSize: 9, fontWeight: 700}}>30% OFF</span>}} />
        <HHProductCard imgLabel="LONG · 172P" brand="Navneet" name="Long Notebook 172 Pages 4-Line" price="₹65" mrp="₹85" rating="4.0" />
        <HHProductCard imgLabel="SQUARED" imgVariant="navy" brand="Navneet" name="Squared Notebook A4 — 160 Pages" price="₹110" mrp="₹140" rating="4.3" badge={{el: <span style={{padding: '3px 7px', borderRadius: 100, background: '#1C2951', color: '#fff', fontSize: 9, fontWeight: 700}}>NEW</span>}} />
        <HHProductCard imgLabel="DRAWING" imgVariant="cream" brand="Doms" name="Drawing Book A3 60 Pages" price="₹95" mrp="₹130" rating="4.5" />
        <HHProductCard imgLabel="REGISTER" brand="Sundaram" name="3 Quire Register Hard Bound" price="₹180" mrp="₹220" rating="4.4" />
        <HHProductCard imgLabel="EXAM PAD" imgVariant="cream" brand="Classmate" name="Exam Pad Clip Board with Notebook" price="₹85" mrp="₹110" rating="4.1" />
      </div>
    </div>
    <div className="hh-home-indicator" />
  </div>
);

// ===== S14 Notifications =====
const S14_Notifications = () => {
  const notifs = [
    {icon: 'box', tint: '#E4F2EB', iconColor: '#2D9B4E', title: 'Order #HH-028491 dispatched', body: 'Your order has been picked up by our delivery partner.', time: '2h ago', unread: true},
    {icon: 'tag', tint: '#F5EBD8', iconColor: '#E8A020', title: 'Flash Sale on Art Supplies', body: 'Up to 40% off on watercolours, sketch pens & drawing books today only.', time: '6h ago', unread: true},
    {icon: 'box', tint: '#E4F2EB', iconColor: '#2D9B4E', title: 'Order Delivered', body: 'Order #HH-028201 was delivered. Rate your experience.', time: 'Yesterday', unread: false},
    {icon: 'bell', tint: '#EAE6F2', iconColor: '#1C2951', title: 'New address added', body: 'Office address saved successfully to your profile.', time: '2 days ago', unread: false},
    {icon: 'tag', tint: '#F5EBD8', iconColor: '#E8A020', title: 'Coupon BACK20 Expires Soon', body: '20% off coupon expires in 2 days. Use it before checkout.', time: '3 days ago', unread: false},
    {icon: 'box', tint: '#E4F2EB', iconColor: '#2D9B4E', title: 'Order Confirmed', body: 'Order #HH-028201 was confirmed and will be packed soon.', time: '4 days ago', unread: false},
  ];
  return (
    <div className="hh-screen" data-screen-label="14 Notifications" style={{background: '#F5F3EF', display: 'flex', flexDirection: 'column'}}>
      <HHStatusBar />
      <div className="hh-appbar">
        <div className="hh-iconbtn"><HHIcon name="back" /></div>
        <div className="hh-appbar-title">Notifications</div>
        <div style={{fontSize: 12, fontWeight: 500, color: '#E8A020'}}>Mark All Read</div>
      </div>
      <div style={{flex: 1, overflowY: 'auto'}}>
        {notifs.map((n, i) => (
          <div key={i} style={{display: 'flex', gap: 12, padding: '14px 16px', background: n.unread ? '#FFFBEF' : 'transparent', borderBottom: '1px solid #EFEEEA', borderLeft: n.unread ? '3px solid #E8A020' : '3px solid transparent'}}>
            <div style={{width: 40, height: 40, borderRadius: 10, background: n.tint, display: 'grid', placeItems: 'center', color: n.iconColor, flexShrink: 0}}>
              <HHIcon name={n.icon} size={20} />
            </div>
            <div style={{flex: 1, minWidth: 0}}>
              <div style={{display: 'flex', justifyContent: 'space-between', gap: 8}}>
                <div style={{fontSize: 13.5, fontWeight: 600, color: '#1A1A2E', lineHeight: 1.3}}>{n.title}</div>
                <div style={{fontSize: 11, color: '#9298A8', flexShrink: 0}}>{n.time}</div>
              </div>
              <div style={{fontSize: 12.5, color: '#4F5369', marginTop: 3, lineHeight: 1.4}}>{n.body}</div>
            </div>
          </div>
        ))}
      </div>
      <div className="hh-home-indicator" />
    </div>
  );
};

Object.assign(window, { S08_Home, S09_Search, S10_SearchResults, S11_Filter, S12_Categories, S13_SubCategory, S14_Notifications });
