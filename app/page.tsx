<section className="category-section section-wrap" id="collection">
        <div className="section-overline">
          <span>02 / EXPLORE THE COLLECTION</span>
          <span>WOMEN & UNISEX</span>
        </div>
        <div className="section-heading-row">
          <div>
            <p className="eyebrow">THE ATLASEN WARDROBE</p>
            <h2>İki ifade.<br /><em>Tek bir tasarım dili.</em></h2>
          </div>
          <p className="section-heading-note">Günlük hayat için geliştirilen, tek başına da birlikte de güçlü duran formlar.</p>
        </div>

        <div className="category-grid">
          <a className="category-card category-women" id="women" href="/collection?category=women">
            <img src={media.women} alt="ATLASEN kadın koleksiyonu için espresso ceket ve taş pantolon görünümü" loading="lazy" />
            <div className="category-shade" />
            <div className="category-index">01 / WOMENSWEAR</div>
            <div className="category-bottom">
              <div><h3>Women</h3><p>Contemporary classic, yeniden yorumlandı.</p></div>
              <span className="round-arrow"><ArrowUpRight size={21} /></span>
            </div>
          </a>
          <a className="category-card category-unisex" id="unisex" href="/collection?category=unisex">
            <img src={media.unisex} alt="ATLASEN unisex koleksiyonu için zeytin overshirt ve koyu pantolon görünümü" loading="lazy" />
            <div className="category-shade" />
            <div className="category-index">02 / UNISEX</div>
            <div className="category-bottom">
              <div><h3>Unisex</h3><p>Modern uniform. Kişisel ifade.</p></div>
              <span className="round-arrow"><ArrowUpRight size={21} /></span>
            </div>
          </a>
        </div>
      </section>

<section className="signature-section section-wrap" id="signature">
        <div className="section-overline">
          <span>04 / THE SIGNATURE PIECE</span>
          <span>ANATOMICAL HEART — THE ART OF CONTRAST</span>
        </div>
        <div className="signature-layout">
          <div className="signature-visual">
            <img src={media.heart} alt="Siyah fermuarlı hoodie üzerinde bordo astar ve anatomik kalp nakışı detaylı tasarım konsepti" loading="lazy" />
            <span className="visual-caption">STUDIO IMAGE / DESIGN CONCEPT 001</span>
            <span className="visual-mark">A.</span>
          </div>
          <div className="signature-copy">
            <p className="eyebrow">FORM FOLLOWS ATTITUDE</p>
            <h2>İçeride<br /><em>başka bir dünya.</em></h2>
            <p className="signature-lead">
              Anatomik kalp; iç dünyayı, yıldızlar yönü ve hayalleri, geometrik çizgiler
              ise kişisel yolu temsil eder. İlk bakışta yalın, yaklaştıkça katmanlı.
            </p>
            <div className="signature-details">
              <div><span>01</span><p><strong>Görünür sadelik</strong>Güçlü silüet, ölçülü grafik dili.</p></div>
              <div><span>02</span><p><strong>İç detay</strong>Bordo astar, özel etiket ve metal donanım.</p></div>
              <div><span>03</span><p><strong>İşçilik</strong>Yüksek yoğunluklu nakış ve ergonomik dikişler.</p></div>
            </div>
            <a className="text-link" href="#design-specs">TASARIM HEDEFLERİNİ GÖR <ArrowUpRight size={16} /></a>
          </div>
        </div>
      </section>

<section className="spec-section section-wrap" id="design-specs">
        <div className="section-overline">
          <span>05 / PRODUCT DEVELOPMENT</span>
          <span>DESIGN TARGETS — NOT FINAL SPECS</span>
        </div>
        <div className="spec-heading">
          <div><p className="eyebrow">THOUGHTFUL BY DESIGN</p><h2>Detayda fark.<br /><em>Giyimde rahatlık.</em></h2></div>
          <p>Teknik değerler üretim numunesi, kumaş tedariki ve kullanım testleriyle kesinleştirilecek tasarım hedefleridir.</p>
        </div>
        <div className="spec-list">
          {designTargets.map((item) => (
            <article className="spec-row" key={item.number}>
              <span className="spec-number">{item.number}</span>
              <div className="spec-title"><span>{item.line}</span><h3>{item.title}</h3></div>
              <p className="spec-notes">{item.notes}</p>
              <div className="spec-weight">{item.detail}</div>
              <ArrowUpRight className="spec-arrow" size={18} />
            </article>
          ))}
        </div>
      </section>

<section className="intro-section section-wrap" id="philosophy">
        <div className="section-overline">
          <span>01 / THE ATLASEN PHILOSOPHY</span>
          <span>DESIGNED IN ISTANBUL</span>
        </div>
        <div className="intro-layout">
          <div className="intro-heading">
            <p className="eyebrow">A DIFFERENT KIND OF UNIFORM</p>
            <h2>Sade görünür.<br /><em>Yakından anlatır.</em></h2>
          </div>
          <div className="intro-copy">
            <p>
              ATLASEN; çağdaş klasik giyimin rafine çizgisini, modern sokak giyiminin
              özgür tavrıyla bir araya getirir. Amacımız yalnızca iyi görünen parçalar
              değil; karakteri, konforu ve detayları birlikte taşıyan tasarımlar yaratmak.
            </p>
            <p>
              Her dikişin, her dokunun ve her oranın bir nedeni olmalı. Dışarıdan
              yalın; yakından özgün.
            </p>
            <a className="text-link" href="#atelier">TASARIM YAKLAŞIMIMIZ <ArrowUpRight size={16} /></a>
          </div>
        </div>
        <div className="principle-row">
          {principles.map((item) => (
            <div className="principle" key={item.number}>
              <span>{item.number}</span>
              <div><strong>{item.title}</strong><p>{item.text}</p></div>
            </div>
          ))}
        </div>
      </section>

<section className="atelier-section" id="atelier">
        <div className="atelier-inner section-wrap">
          <div className="atelier-topline"><span>06 / ATLASEN ATELIER</span><span>FROM IDEA TO OBJECT</span></div>
          <div className="atelier-content">
            <p className="eyebrow eyebrow-light"><Sparkles size={14} /> THE HOUSE OF CREATION</p>
            <h2>Bir marka değil.<br /><em>Bir tasarım evi.</em></h2>
            <p>
              ATLASEN’in uzun vadeli vizyonu; kendi tasarım dilini, ürün geliştirme
              sistemini, üretim ağını ve yaratıcı topluluğunu kuran bağımsız bir moda evi.
            </p>
            <div className="atelier-points">
              <span><Check size={15} /> Özgün tasarım ve marka kimliği</span>
              <span><Check size={15} /> Kontrollü ürün geliştirme ve üretim</span>
              <span><Check size={15} /> Tasarımcılarla açık iş birliği modeli</span>
            </div>
            <a className="button button-light" href="#journal">ATLASEN’İN YAKLAŞIMI <ArrowUpRight size={16} /></a>
          </div>
          <div className="atelier-seal"><span>ATLASEN</span><i>®</i><small>INDEPENDENT<br />FASHION HOUSE</small></div>
        </div>
      </section>

<section className="journal-section section-wrap" id="journal">
        <div className="section-overline">
          <span>07 / NOTES FROM THE STUDIO</span>
          <span>PROCESS / MATERIAL / CULTURE</span>
        </div>
        <div className="journal-layout">
          <div><p className="eyebrow">BEHIND THE FORM</p><h2>İlhamdan<br /><em>ürüne.</em></h2></div>
          <div className="journal-copy">
            <p>
              Koleksiyon geliştirme süreci yalnızca bir görünüm seçmekten ibaret değil.
              Kalıp, kumaş gramajı, dikiş geometrisi, aksesuar, astar ve kullanım testleri
              aynı tasarım kararının parçaları.
            </p>
            <a className="text-link" href="#design-specs">GELİŞTİRME NOTLARINI İNCELE <ArrowUpRight size={16} /></a>
          </div>
        </div>
      </section>

<section className="closing-section">
        <div className="closing-image">
          <img src={media.hero} alt="ATLASEN koleksiyonunun kadın ve unisex ortak stil dili" loading="lazy" />
          <div className="closing-shade" />
        </div>
        <div className="closing-copy">
          <p className="eyebrow eyebrow-light">ATLASEN / EST. IN INTENTION</p>
          <h2>Wear your<br /><em>own direction.</em></h2>
          <a className="button button-light" href="#top">BAŞA DÖN <ArrowUpRight size={16} /></a>
        </div>
      </section>