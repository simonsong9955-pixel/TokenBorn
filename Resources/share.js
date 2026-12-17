// TokenBorn Social Share Module — Native Official Logos + H4×V4 Black-Gold Cyber Poster
(function () {
  const PLATFORMS = [
    {
      id: 'twitter', name: 'X (Twitter)', ratio: '16:9', layout: 'wide',
      url: 'https://x.com/intent/tweet?text=',
      bg: '#000', border: 'rgba(255,255,255,.18)',
      svg: '<svg width="18" height="18" viewBox="0 0 24 24" fill="#fff"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>'
    },
    {
      id: 'instagram', name: 'Instagram', ratio: '3:4', layout: 'tall',
      url: 'https://www.instagram.com/',
      bg: 'radial-gradient(circle at 30% 107%, #fdf497 0%, #fdf497 5%, #fd5949 45%, #d6249f 60%, #285AEB 90%)', border: 'transparent',
      svg: '<svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><rect x="2.5" y="2.5" width="19" height="19" rx="5.5"/><circle cx="12" cy="12" r="4.3"/><circle cx="17.5" cy="6.5" r="1.2" fill="#fff" stroke="none"/></svg>'
    },
    {
      id: 'tiktok', name: 'TikTok', ratio: '3:4', layout: 'tall',
      url: 'https://www.tiktok.com/upload',
      bg: '#010101', border: 'rgba(255,255,255,.16)',
      svg: '<svg width="19" height="19" viewBox="0 0 24 24"><path fill="#25F4EE" d="M16.6 5.82s.51.5 0 0A4.28 4.28 0 0 1 15.54 3h-3.09v12.4a2.59 2.59 0 0 1-2.59 2.5c-1.42 0-2.6-1.16-2.6-2.6 0-1.72 1.66-3.01 3.37-2.48V9.66c-3.45-.46-6.47 2.22-6.47 5.64 0 3.33 2.76 5.7 5.69 5.7 3.14 0 5.69-2.55 5.69-5.7V9.01a7.35 7.35 0 0 0 4.3 1.38V7.3s-1.88.09-3.24-1.48z" transform="translate(-0.7,-0.7)"/><path fill="#FE2C55" d="M16.6 5.82s.51.5 0 0A4.28 4.28 0 0 1 15.54 3h-3.09v12.4a2.59 2.59 0 0 1-2.59 2.5c-1.42 0-2.6-1.16-2.6-2.6 0-1.72 1.66-3.01 3.37-2.48V9.66c-3.45-.46-6.47 2.22-6.47 5.64 0 3.33 2.76 5.7 5.69 5.7 3.14 0 5.69-2.55 5.69-5.7V9.01a7.35 7.35 0 0 0 4.3 1.38V7.3s-1.88.09-3.24-1.48z" transform="translate(0.7,0.7)"/><path fill="#FFFFFF" d="M16.6 5.82s.51.5 0 0A4.28 4.28 0 0 1 15.54 3h-3.09v12.4a2.59 2.59 0 0 1-2.59 2.5c-1.42 0-2.6-1.16-2.6-2.6 0-1.72 1.66-3.01 3.37-2.48V9.66c-3.45-.46-6.47 2.22-6.47 5.64 0 3.33 2.76 5.7 5.69 5.7 3.14 0 5.69-2.55 5.69-5.7V9.01a7.35 7.35 0 0 0 4.3 1.38V7.3s-1.88.09-3.24-1.48z"/></svg>'
    },
    {
      id: 'facebook', name: 'Facebook', ratio: '16:9', layout: 'wide',
      url: 'https://www.facebook.com/',
      bg: '#1877F2', border: 'transparent',
      svg: '<svg width="19" height="19" viewBox="0 0 24 24" fill="#fff"><path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z"/></svg>'
    },
    {
      id: 'meta', name: 'Meta', ratio: '16:9', layout: 'wide',
      url: 'https://www.threads.net/',
      bg: 'linear-gradient(135deg,#0082FB,#0064E0)', border: 'transparent',
      svg: '<svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M6.8 16.5c-2.3 0-3.8-1.9-3.8-4.5 0-3 1.9-5.5 4.2-5.5 2 0 3.3 1.7 4.8 4.4 1.5-2.7 2.8-4.4 4.8-4.4 2.3 0 4.2 2.5 4.2 5.5 0 2.6-1.5 4.5-3.8 4.5-2 0-3.4-1.6-5.2-4.5-1.8 2.9-3.2 4.5-5.2 4.5z"/></svg>'
    },
    {
      id: 'universal', name: 'Universal', nameMap: { 'zh-CN': '通用横图', 'zh-TW': '通用橫圖', 'en': 'Universal', 'ja': '汎用横長', 'ko': '공용 가로' },
      ratio: '16:9', layout: 'wide',
      url: '',
      bg: 'linear-gradient(135deg,#334155,#1e293b)', border: 'rgba(251,191,36,.38)',
      svg: '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fde68a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9.5"/><path d="M2.5 12h19"/><path d="M12 2.5a14.5 14.5 0 0 1 0 19 14.5 14.5 0 0 1 0-19z"/></svg>'
    }
  ];

  function rr(c, x, y, w, h, r) {
    c.beginPath();
    c.moveTo(x + r, y);
    c.arcTo(x + w, y, x + w, y + h, r);
    c.arcTo(x + w, y + h, x, y + h, r);
    c.arcTo(x, y + h, x, y, r);
    c.arcTo(x, y, x + w, y, r);
    c.closePath();
  }

  function loadImg(src) {
    return new Promise(res => {
      const im = new Image();
      im.onload = () => res(im);
      im.onerror = () => res(null);
      im.src = src;
    });
  }

  function shareLabels(lang) {
    const map = {
      'zh-CN': { title: '分享我的算力骑士', sub: '选择平台自动生成黑金赛博战报图', copy: '📋 复制图片', save: '⬇ 保存桌面', open: '↗ 去发布', copied: '已复制高清图到剪贴板 ✓', saved: '已保存到桌面 ✓', back: '← 换平台', total: '累计消耗', d7: '7 日消耗', month: '当月消耗', peak: '峰值单日', models: '驱动大模型', unit: '{n} 个模型' },
      'zh-TW': { title: '分享我的算力騎士', sub: '選擇平台自動生成黑金賽博戰報圖', copy: '📋 複製圖片', save: '⬇ 儲存桌面', open: '↗ 前往發布', copied: '已複製高畫質圖到剪貼簿 ✓', saved: '已儲存到桌面 ✓', back: '← 換平台', total: '累計消耗', d7: '7 日消耗', month: '當月消耗', peak: '峰值單日', models: '驅動大模型', unit: '{n} 個模型' },
      'en':    { title: 'Share Compute Knight', sub: 'Pick a platform to generate your prestige card', copy: '📋 Copy PNG', save: '⬇ Save Desktop', open: '↗ Open & Post', copied: 'HD poster copied to clipboard ✓', saved: 'Saved to Desktop ✓', back: '← Platforms', total: 'TOTAL TOKENS', d7: 'LAST 7 DAYS', month: 'THIS MONTH', peak: 'PEAK DAY', models: 'AI MODELS', unit: '{n} Models' },
      'ja':    { title: '騎士カードをシェア', sub: 'プラットフォーム別の戦績ポスターを自動生成', copy: '📋 画像コピー', save: '⬇ デスクトップ保存', open: '↗ 投稿を開く', copied: 'クリップボードにコピー完了 ✓', saved: 'デスクトップに保存完了 ✓', back: '← プラットフォーム', total: '累計消費', d7: '直近7日間', month: '今月消費', peak: '1日最大', models: '利用AIモデル', unit: '{n} モデル' },
      'ko':    { title: '연산 기사 공유하기', sub: '플랫폼에 맞는 블랙골드 전적 카드를 자동 생성', copy: '📋 이미지 복사', save: '⬇ 바탕화면 저장', open: '↗ 게시하기', copied: '클립보드에 복사됨 ✓', saved: '바탕화면에 저장됨 ✓', back: '← 플랫폼 선택', total: '누적 소모', d7: '최근 7일', month: '이번 달', peak: '일일 최고', models: '사용 AI 모델', unit: '{n}개 모델' }
    };
    return map[lang] || map['en'];
  }

  async function renderPrestigeCyberPoster(canvas, platId, data) {
    const P = PLATFORMS.find(x => x.id === platId) || PLATFORMS[0];
    const isWide = P.layout === 'wide';
    const W = isWide ? 1200 : 900;
    const H = isWide ? 675 : 1200;
    canvas.width = W;
    canvas.height = H;
    const c = canvas.getContext('2d');
    const lb = shareLabels(data.lang);

    const heroIm = await loadImg(data.heroSrc);
    const logoIms = (await Promise.all(data.logos.slice(0, 4).map(loadImg))).filter(Boolean);

    // 1. Clear to transparent outside the gold-bordered card (zero outer page margin!)
    c.clearRect(0, 0, W, H);

    // 2. Clip everything strictly inside the edge-to-edge rounded gold card (inset only 2px for crisp stroke)
    c.save();
    rr(c, 2, 2, W - 4, H - 4, 24);
    c.clip();

    // Obsidian dark card base (H4)
    const bg = c.createLinearGradient(0, 0, W, H);
    bg.addColorStop(0, '#07080c');
    bg.addColorStop(0.5, '#120d11');
    bg.addColorStop(1, '#08090d');
    c.fillStyle = bg;
    c.fillRect(0, 0, W, H);

    // Subtle tech grid inside
    c.strokeStyle = 'rgba(255,255,255,0.028)';
    c.lineWidth = 1;
    for (let x = 0; x < W; x += 48) { c.beginPath(); c.moveTo(x, 0); c.lineTo(x, H); c.stroke(); }
    for (let y = 0; y < H; y += 48) { c.beginPath(); c.moveTo(0, y); c.lineTo(W, y); c.stroke(); }

    // Upper diagonal crimson-rose tech beam
    const beam1 = c.createLinearGradient(0, 0, W, H * 0.5);
    beam1.addColorStop(0, 'rgba(225, 29, 72, 0.24)');
    beam1.addColorStop(0.55, 'rgba(190, 24, 93, 0.16)');
    beam1.addColorStop(1, 'rgba(244, 63, 94, 0.08)');
    c.fillStyle = beam1;
    c.beginPath();
    if (isWide) {
      c.moveTo(0, 260); c.lineTo(W, 20); c.lineTo(W, 230); c.lineTo(0, 470);
    } else {
      c.moveTo(0, 260); c.lineTo(W, 80); c.lineTo(W, 380); c.lineTo(0, 560);
    }
    c.closePath();
    c.fill();

    // Crisp laser edge along beam 1
    c.strokeStyle = 'rgba(244, 63, 94, 0.36)';
    c.lineWidth = 1.5;
    c.beginPath();
    if (isWide) { c.moveTo(0, 260); c.lineTo(W, 20); }
    else { c.moveTo(0, 260); c.lineTo(W, 80); }
    c.stroke();

    // Lower diagonal deep crimson-amber tech beam
    const beam2 = c.createLinearGradient(0, H * 0.4, W, H);
    beam2.addColorStop(0, 'rgba(244, 63, 94, 0.17)');
    beam2.addColorStop(0.6, 'rgba(234, 88, 12, 0.13)');
    beam2.addColorStop(1, 'rgba(251, 191, 36, 0.08)');
    c.fillStyle = beam2;
    c.beginPath();
    if (isWide) {
      c.moveTo(0, 560); c.lineTo(W, 320); c.lineTo(W, 470); c.lineTo(0, 710);
    } else {
      c.moveTo(0, 740); c.lineTo(W, 560); c.lineTo(W, 770); c.lineTo(0, 950);
    }
    c.closePath();
    c.fill();

    c.strokeStyle = 'rgba(251, 113, 133, 0.28)';
    c.lineWidth = 1.2;
    c.beginPath();
    if (isWide) { c.moveTo(0, 560); c.lineTo(W, 320); }
    else { c.moveTo(0, 740); c.lineTo(W, 560); }
    c.stroke();

    // Hero gold-crimson aura spotlight
    const hx = isWide ? 285 : W / 2;
    const hy = isWide ? 355 : 375;
    const gl = c.createRadialGradient(hx, hy, 18, hx, hy, isWide ? 275 : 300);
    gl.addColorStop(0, 'rgba(251, 191, 36, 0.34)');
    gl.addColorStop(0.5, 'rgba(225, 29, 72, 0.16)');
    gl.addColorStop(1, 'rgba(0, 0, 0, 0)');
    c.fillStyle = gl;
    c.fillRect(0, 0, W, H);

    // Draw current skin hero sprite (bounded fit so all 14 skins Lv.1~Lv.1000 align cleanly in the fixed template)
    if (heroIm) {
      // Trim transparent margins so every knight tier renders at full heroic scale (matching Lv.388 Dark Lord)
      let sx = 0, sy = 0, sw = heroIm.naturalWidth, sh = heroIm.naturalHeight;
      try {
        const tc = document.createElement('canvas');
        tc.width = sw; tc.height = sh;
        const tx = tc.getContext('2d');
        tx.drawImage(heroIm, 0, 0);
        const px = tx.getImageData(0, 0, sw, sh).data;
        let minX = sw, minY = sh, maxX = -1, maxY = -1;
        for (let y = 0; y < sh; y++) {
          for (let x = 0; x < sw; x++) {
            if (px[(y * sw + x) * 4 + 3] > 16) {
              if (x < minX) minX = x;
              if (x > maxX) maxX = x;
              if (y < minY) minY = y;
              if (y > maxY) maxY = y;
            }
          }
        }
        if (maxX >= minX && maxY >= minY) {
          sx = minX; sy = minY; sw = maxX - minX + 1; sh = maxY - minY + 1;
        }
      } catch (_) {}
      const maxH = isWide ? 470 : 450;
      const maxW = isWide ? 450 : 560;
      const sc = Math.min(maxH / sh, maxW / sw);
      const dw = sw * sc;
      const dh = sh * sc;
      const bottomY = isWide ? 585 : 590;
      c.save();
      c.imageSmoothingEnabled = false;
      c.shadowColor = 'rgba(251, 191, 36, 0.45)';
      c.shadowBlur = 24;
      c.drawImage(heroIm, sx, sy, sw, sh, hx - dw / 2, bottomY - dh, dw, dh);
      c.restore();
    }
    c.restore();

    // 3. H4 Gold Hairline Border (edge-to-edge, zero outer frame)
    rr(c, 2, 2, W - 4, H - 4, 24);
    const gd = c.createLinearGradient(0, 0, W, H);
    gd.addColorStop(0, '#fef08a');
    gd.addColorStop(0.48, '#b45309');
    gd.addColorStop(1, '#fde047');
    c.strokeStyle = gd;
    c.lineWidth = 3;
    c.stroke();

    // 4. Typography & Metrics (H4 luxury layout)
    const cname = (data.customName || '').trim();
    if (isWide) {
      c.fillStyle = '#fde047';
      c.font = '700 15px -apple-system,sans-serif';
      c.fillText(cname ? ('TOKENBORN · ' + cname.toUpperCase()) : 'TOKENBORN · PRESTIGE EDITION', 520, 82);

      if (cname) {
        let nameSize = cname.length > 10 ? 42 : (cname.length > 7 ? 48 : 56);
        c.fillStyle = '#ffffff';
        c.font = '900 ' + nameSize + 'px -apple-system,sans-serif';
        c.fillText(cname, 520, 148);
        const nw = c.measureText(cname).width;
        const lvSize = Math.min(48, nameSize - 4);
        c.fillStyle = '#fde047';
        c.font = '900 ' + lvSize + 'px -apple-system,sans-serif';
        const lvX = Math.min(930, 520 + nw + 20);
        c.fillText('Lv.' + data.lv, lvX, 146);
        c.fillStyle = '#f59e0b';
        c.font = '700 20px -apple-system,sans-serif';
        const stkStr = data.streak > 0 ? ('  ·  🔥 ' + data.streak + (data.lang === 'en' ? 'd' : data.lang === 'ja' ? '日' : data.lang === 'ko' ? '일' : '天')) : '';
        c.fillText(data.title + ' · ' + data.rank + stkStr, 520, 184);
      } else {
        c.fillStyle = '#ffffff';
        c.font = '900 74px -apple-system,sans-serif';
        const lvText = 'Lv.' + data.lv;
        c.fillText(lvText, 520, 170);
        const lvW = c.measureText(lvText).width;
        c.fillStyle = '#f59e0b';
        c.font = '800 24px -apple-system,sans-serif';
        const stkStr = data.streak > 0 ? (' · 🔥' + data.streak + (data.lang === 'en' ? 'd' : data.lang === 'ja' ? '日' : data.lang === 'ko' ? '일' : '天')) : '';
        c.fillText(data.title + ' · ' + data.rank + stkStr, Math.min(840, 520 + lvW + 22), 164);
      }

      c.strokeStyle = 'rgba(251,191,36,0.35)';
      c.lineWidth = 1;
      c.beginPath(); c.moveTo(520, 204); c.lineTo(1132, 204); c.stroke();

      const stats = [
        [lb.total, data.total, '#fafafa'],
        [lb.d7,    data.d7,    '#fafafa'],
        [lb.month, data.month, '#fafafa'],
        [lb.peak,  data.peak,  '#fde047']
      ];
      stats.forEach((it, idx) => {
        const bx = 520 + (idx % 2) * 310;
        const by = 246 + Math.floor(idx / 2) * 116;
        c.fillStyle = '#a1a1aa';
        c.font = '600 14px -apple-system,sans-serif';
        c.fillText(it[0] + (idx === 3 && data.peakDay ? ' · ' + data.peakDay : ''), bx, by);
        c.fillStyle = it[2];
        c.font = '900 42px -apple-system,sans-serif';
        c.fillText(it[1], bx, by + 50);
      });

      c.strokeStyle = 'rgba(251,191,36,0.25)';
      c.beginPath(); c.moveTo(520, 488); c.lineTo(1132, 488); c.stroke();

      c.fillStyle = '#d4d4d8';
      c.font = '700 15px -apple-system,sans-serif';
      c.fillText(lb.models + ': ' + lb.unit.replace('{n}', data.modelCount), 520, 538);

      let lx = 520;
      logoIms.forEach(im => {
        c.save(); rr(c, lx, 558, 38, 38, 9); c.clip(); c.drawImage(im, lx, 558, 38, 38); c.restore();
        lx += 50;
      });
      if (data.modelCount > logoIms.length) {
        rr(c, lx, 558, 42, 38, 9); c.fillStyle = 'rgba(255,255,255,0.12)'; c.fill();
        c.fillStyle = '#f8fafc'; c.font = '700 15px -apple-system,sans-serif'; c.textAlign = 'center';
        c.fillText('+' + (data.modelCount - logoIms.length), lx + 21, 583); c.textAlign = 'left';
      }
      c.textAlign = 'right';
      c.fillStyle = 'rgba(253,224,71,0.55)';
      c.font = '600 13px -apple-system,sans-serif';
      c.fillText('TokenBorn for macOS', 1132, 584);
      c.textAlign = 'left';
    } else {
      // Vertical 3:4 twin of H4 × V4 Black-Gold Crimson Cyber
      c.textAlign = 'center';
      c.fillStyle = '#fde047';
      c.font = '800 18px -apple-system,sans-serif';
      c.fillText(cname ? ('TOKENBORN · ' + cname.toUpperCase()) : 'TOKENBORN · PRESTIGE EDITION', W / 2, 86);

      if (cname) {
        const vSize = cname.length > 9 ? 48 : 58;
        c.fillStyle = '#ffffff';
        c.font = '900 ' + vSize + 'px -apple-system,sans-serif';
        c.fillText(cname + '  Lv.' + data.lv, W / 2, 666);
      } else {
        c.fillStyle = '#ffffff';
        c.font = '900 84px -apple-system,sans-serif';
        c.fillText('Lv.' + data.lv, W / 2, 668);
      }

      c.fillStyle = '#f59e0b';
      c.font = '800 26px -apple-system,sans-serif';
      const stkStrV = data.streak > 0 ? (' · 🔥 ' + data.streak + (data.lang === 'en' ? 'd' : data.lang === 'ja' ? '日' : data.lang === 'ko' ? '일' : '天')) : '';
      c.fillText(data.title + ' · ' + data.rank + stkStrV, W / 2, 714);
      c.textAlign = 'left';

      c.strokeStyle = 'rgba(251,191,36,0.35)';
      c.lineWidth = 1;
      c.beginPath(); c.moveTo(76, 746); c.lineTo(W - 76, 746); c.stroke();

      const stats = [
        [lb.total, data.total, '#fafafa'],
        [lb.d7,    data.d7,    '#fafafa'],
        [lb.month, data.month, '#fafafa'],
        [lb.peak,  data.peak,  '#fde047']
      ];
      stats.forEach((it, idx) => {
        const bx = 84 + (idx % 2) * 390;
        const by = 796 + Math.floor(idx / 2) * 124;
        c.fillStyle = '#a1a1aa';
        c.font = '600 16px -apple-system,sans-serif';
        c.fillText(it[0] + (idx === 3 && data.peakDay ? ' · ' + data.peakDay : ''), bx, by);
        c.fillStyle = it[2];
        c.font = '900 48px -apple-system,sans-serif';
        c.fillText(it[1], bx, by + 58);
      });

      c.strokeStyle = 'rgba(251,191,36,0.25)';
      c.beginPath(); c.moveTo(76, 1034); c.lineTo(W - 76, 1034); c.stroke();

      c.fillStyle = '#d4d4d8';
      c.font = '700 16px -apple-system,sans-serif';
      c.fillText(lb.models + ': ' + lb.unit.replace('{n}', data.modelCount), 84, 1084);

      let lx = 84;
      logoIms.forEach(im => {
        c.save(); rr(c, lx, 1102, 42, 42, 10); c.clip(); c.drawImage(im, lx, 1102, 42, 42); c.restore();
        lx += 54;
      });
      if (data.modelCount > logoIms.length) {
        rr(c, lx, 1102, 46, 42, 10); c.fillStyle = 'rgba(255,255,255,0.12)'; c.fill();
        c.fillStyle = '#f8fafc'; c.font = '700 16px -apple-system,sans-serif'; c.textAlign = 'center';
        c.fillText('+' + (data.modelCount - logoIms.length), lx + 23, 1129); c.textAlign = 'left';
      }
      c.textAlign = 'right';
      c.fillStyle = 'rgba(253,224,71,0.55)';
      c.font = '600 14px -apple-system,sans-serif';
      c.fillText('TokenBorn for macOS', W - 84, 1130);
      c.textAlign = 'left';
    }
  }

  window.tbOpenShareModal = function (ctx) {
    const lb = shareLabels(ctx.lang);
    const titleEl = document.getElementById('title');
    const detailEl = document.getElementById('detail');
    const modalEl = document.getElementById('modal');
    titleEl.textContent = lb.title;

    const renderPicker = () => {
      const cardHtml = p => {
        const nm = (p.nameMap && p.nameMap[ctx.lang]) || p.name;
        return `<button type="button" class="soc-btn" data-pid="${p.id}">
        <span class="soc-ico" style="background:${p.bg};border:1px solid ${p.border}">${p.svg}</span>
        <span class="soc-nm">${nm}</span>
        <span class="soc-rt">${p.ratio}</span>
      </button>`;
      };
      detailEl.innerHTML = `<p class="dim" style="margin:0 0 10px">${lb.sub}</p>
        <div class="soc-grid">${PLATFORMS.map(cardHtml).join('')}</div>`;
      detailEl.querySelectorAll('.soc-btn').forEach(btn => {
        btn.onclick = () => showPoster(btn.dataset.pid);
      });
    };

    const showPoster = async (pid) => {
      const P = PLATFORMS.find(x => x.id === pid) || PLATFORMS[0];
      const pName = (P.nameMap && P.nameMap[ctx.lang]) || P.name;
      detailEl.innerHTML = `<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:8px">
          <button type="button" id="shBack" style="font-size:11.5px;padding:3px 9px;border-radius:7px;background:rgba(255,255,255,.08);color:#cbd5e1;cursor:pointer">${lb.back}</button>
          <span class="dim" style="font-size:11px">${pName} · ${P.ratio}</span>
        </div>
        <div style="display:flex;justify-content:center;padding:2px 0">
          <canvas id="shCanvas" style="max-width:100%;max-height:245px;border-radius:10px;display:block"></canvas>
        </div>
        <div id="shStatus" style="font-size:11px;color:#6ff5cf;min-height:16px;text-align:center;margin:6px 0 4px"></div>
        <div style="display:flex;gap:7px">
          <button type="button" id="shCopy" style="flex:1;padding:7px;border-radius:8px;background:#7c3aed;color:#fff;font-size:12px;font-weight:700;cursor:pointer">${lb.copy}</button>
          <button type="button" id="shSave" style="flex:1;padding:7px;border-radius:8px;background:rgba(255,255,255,.1);color:#e2e8f0;font-size:12px;font-weight:600;cursor:pointer">${lb.save}</button>
          ${P.url ? `<button type="button" id="shOpen" style="flex:1;padding:7px;border-radius:8px;background:rgba(251,191,36,.18);border:1px solid rgba(251,191,36,.45);color:#fde68a;font-size:12px;font-weight:700;cursor:pointer">${lb.open}</button>` : ''}
        </div>`;

      const cv = document.getElementById('shCanvas');
      const status = document.getElementById('shStatus');
      await renderPrestigeCyberPoster(cv, pid, ctx);

      const sendPng = (mode) => {
        try {
          const b64 = cv.toDataURL('image/png').split(',')[1];
          const who = (ctx.customName || '').trim();
          const shareText = ctx.lang === 'zh-CN'
            ? `${who ? who + ' 的 ' : '我的 '}TokenBorn 算力骑士已进化到 Lv.${ctx.lv}（${ctx.title}）！累计消耗 ${ctx.total} Token，峰值单日 ${ctx.peak} #TokenBorn #AI`
            : ctx.lang === 'zh-TW'
            ? `${who ? who + ' 的 ' : '我的 '}TokenBorn 算力騎士已進化到 Lv.${ctx.lv}（${ctx.title}）！累計消耗 ${ctx.total} Token，峰值單日 ${ctx.peak} #TokenBorn #AI`
            : ctx.lang === 'ja'
            ? `${who ? who + ' の ' : '私の '}TokenBorn 騎士が Lv.${ctx.lv}（${ctx.title}）に進化！累計 ${ctx.total} Token 消費、1日最大 ${ctx.peak} #TokenBorn #AI`
            : ctx.lang === 'ko'
            ? `${who ? who + '의 ' : '나의 '}TokenBorn 기사가 Lv.${ctx.lv}(${ctx.title})로 진화했습니다! 누적 ${ctx.total} 토큰 소모, 일일 최고 ${ctx.peak} #TokenBorn #AI`
            : `${who ? who + "'s " : 'My '}TokenBorn Compute Knight reached Lv.${ctx.lv} (${ctx.title})! ${ctx.total} tokens burned across ${ctx.modelCount} AI models. #TokenBorn #AI`;
          const openUrl = P.url ? (P.id === 'twitter' ? P.url + encodeURIComponent(shareText) : P.url) : '';
          window.tbShareDone = (m, ok, info) => {
            if (!status) return;
            status.style.color = ok ? '#6ff5cf' : '#ff7b86';
            status.textContent = ok ? (m === 'save' ? lb.saved + ' (' + info + ')' : lb.copied) : ('Error: ' + info);
          };
          ctx.send({ sharePoster: { mode, platform: pid, lv: ctx.lv, png: b64, url: openUrl } });
          if (mode !== 'save') {
            status.style.color = '#6ff5cf';
            status.textContent = lb.copied;
          }
        } catch (err) {
          status.style.color = '#ff7b86';
          status.textContent = 'Export failed: ' + (err && err.message ? err.message : String(err));
        }
      };

      document.getElementById('shBack').onclick = renderPicker;
      document.getElementById('shCopy').onclick = () => sendPng('copy');
      document.getElementById('shSave').onclick = () => sendPng('save');
      if (document.getElementById('shOpen')) {
        document.getElementById('shOpen').onclick = () => sendPng('open');
      }
      if (pid === 'save') sendPng('save');
    };

    renderPicker();
    modalEl.showModal();
  };
})();
