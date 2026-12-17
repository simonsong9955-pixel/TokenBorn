// TokenBorn Explore Modal: Left Sidebar (Global Leaderboard + Achievements, both Coming Soon)
(function () {
  function labels(lang) {
    const M = {
      'zh-CN': {
        title: '🧭 探索',
        tabRank: '🏆 全球排行',
        tabAch: '🎖 成就勋章',
        badge: 'COMING SOON · 敬请期待',
        rankTitle: '🏆 全球算力排行榜',
        rankLead: '暂未开启，后续版本开放',
        rankDesc: '开放后可自愿加入全球赛季，与全球 AI 开发者比拼等级与峰值算力。',
        achTitle: '🎖 骑士成就勋章',
        achLead: '暂未开启，后续版本开放',
        achDesc: '单日破亿、多模指挥官、连续打卡等专属荣誉勋章正在打磨中。',
        lvLbl: '当前等级',
        tokLbl: '累计算力'
      },
      'zh-TW': {
        title: '🧭 探索',
        tabRank: '🏆 全球排行',
        tabAch: '🎖 成就勳章',
        badge: 'COMING SOON · 敬請期待',
        rankTitle: '🏆 全球算力排行榜',
        rankLead: '暫未開啟，後續版本開放',
        rankDesc: '開放後可自願加入全球賽季，與全球 AI 開發者比拚等級與峰值算力。',
        achTitle: '🎖 騎士成就勳章',
        achLead: '暫未開啟，後續版本開放',
        achDesc: '單日破億、多模指揮官、連續打卡等專屬榮譽勳章正在打磨中。',
        lvLbl: '目前等級',
        tokLbl: '累計算力'
      },
      'en': {
        title: '🧭 Explore',
        tabRank: '🏆 Ranking',
        tabAch: '🎖 Badges',
        badge: 'COMING SOON',
        rankTitle: '🏆 Global Leaderboard',
        rankLead: 'Coming in a future update',
        rankDesc: 'Opt-in global seasons to compare Knight Level & compute peaks worldwide.',
        achTitle: '🎖 Knight Achievements',
        achLead: 'Coming in a future update',
        achDesc: 'Unlockable badges like 100M Club, Fleet Commander & Streak Master are on the way.',
        lvLbl: 'Level',
        tokLbl: 'Total'
      },
      'ja': {
        title: '🧭 探索',
        tabRank: '🏆 世界順位',
        tabAch: '🎖 実績勲章',
        badge: 'COMING SOON · 近日公開',
        rankTitle: '🏆 世界算力ランキング',
        rankLead: '未公開 · 今後の更新で開放',
        rankDesc: '世界中の AI 開発者と騎士レベルやピーク算力を競うシーズン機能を追加予定。',
        achTitle: '🎖 騎士実績バッジ',
        achLead: '未公開 · 今後の更新で開放',
        achDesc: '1日1億突破・マルチ司令官・連続達成などの勲章システムを準備中です。',
        lvLbl: '現在 Lv',
        tokLbl: '累計算力'
      },
      'ko': {
        title: '🧭 탐색',
        tabRank: '🏆 세계 랭킹',
        tabAch: '🎖 업적 배지',
        badge: 'COMING SOON · 오픈 예정',
        rankTitle: '🏆 글로벌 연산 랭킹',
        rankLead: '미오픈 · 추후 업데이트 예정',
        rankDesc: '전 세계 AI 개발자들과 기사 레벨과 연산량을 겨루는 시즌 랭킹이 추가됩니다.',
        achTitle: '🎖 기사 업적 배지',
        achLead: '미오픈 · 추후 업데이트 예정',
        achDesc: '일일 1억 돌파, 멀티 지휘관, 연속 달성 등 전용 배지가 곧 오픈됩니다.',
        lvLbl: '현재 레벨',
        tokLbl: '누적 연산'
      }
    };
    return M[lang] || M['en'];
  }

  window.tbOpenExploreModal = function (ctx) {
    const lb = labels(ctx.lang);
    document.getElementById('title').textContent = lb.title;
    const detail = document.getElementById('detail');

    const statBar = `
      <div style="width:100%;margin-top:4px;display:grid;grid-template-columns:1fr 1fr;gap:6px">
        <div style="padding:6px 6px;border-radius:9px;background:rgba(255,255,255,.06);border:1px solid rgba(255,255,255,.11);text-align:center">
          <div style="font-size:10px;color:#94a3b8;margin-bottom:2px">${lb.lvLbl}</div>
          <div style="font-size:13.5px;font-weight:800;color:#fde68a;font-variant-numeric:tabular-nums;white-space:nowrap">Lv.${ctx.lv}</div>
        </div>
        <div style="padding:6px 6px;border-radius:9px;background:rgba(255,255,255,.06);border:1px solid rgba(255,255,255,.11);text-align:center">
          <div style="font-size:10px;color:#94a3b8;margin-bottom:2px">${lb.tokLbl}</div>
          <div style="font-size:13.5px;font-weight:800;color:#69c6ff;font-variant-numeric:tabular-nums;white-space:nowrap">${ctx.total}</div>
        </div>
      </div>`;

    detail.innerHTML = `
      <div style="display:grid;grid-template-columns:88px 1fr;gap:10px;min-height:236px;margin-top:4px">
        <div class="ex-side" style="padding-right:8px">
          <button type="button" class="ex-tab on" id="exTabRank">${lb.tabRank}</button>
          <button type="button" class="ex-tab" id="exTabAch">${lb.tabAch}</button>
        </div>

        <div class="ex-main" id="exPaneRank" style="border-radius:12px;overflow:hidden">
          <div class="ex-blur" style="padding:8px">
            <div class="ex-rk"><span>🥇 #1 CyberKnight</span><span style="font-variant-numeric:tabular-nums">Lv.942</span></div>
            <div class="ex-rk"><span>🥈 #2 TokyoDev</span><span style="font-variant-numeric:tabular-nums">Lv.815</span></div>
            <div class="ex-rk"><span>🥉 #3 SeoulCoder</span><span style="font-variant-numeric:tabular-nums">Lv.764</span></div>
            <div class="ex-rk"><span>#4 ByteForge</span><span style="font-variant-numeric:tabular-nums">Lv.690</span></div>
            <div class="ex-rk"><span>#5 TokenMaster</span><span style="font-variant-numeric:tabular-nums">Lv.520</span></div>
          </div>
          <div class="ex-soon" style="padding:14px 12px;gap:6px">
            <span class="ex-badge">${lb.badge}</span>
            <div style="font-size:14px;font-weight:800;color:#fff;white-space:nowrap">${lb.rankTitle}</div>
            <div style="font-size:11.5px;font-weight:700;color:#fde68a;white-space:nowrap">${lb.rankLead}</div>
            <div style="font-size:10.5px;color:#cbd5e1;line-height:1.5">${lb.rankDesc}</div>
            ${statBar}
          </div>
        </div>

        <div class="ex-main" id="exPaneAch" style="display:none;border-radius:12px;overflow:hidden">
          <div class="ex-blur" style="padding:8px;display:grid;grid-template-columns:1fr 1fr;gap:6px">
            <div class="ex-rk"><span>💥 单日破亿</span></div>
            <div class="ex-rk"><span>⚔️ 多模指挥</span></div>
            <div class="ex-rk"><span>🔥 七日连胜</span></div>
            <div class="ex-rk"><span>🦋 破茧成神</span></div>
            <div class="ex-rk"><span>🌕 满月战神</span></div>
            <div class="ex-rk"><span>👑 创世之路</span></div>
          </div>
          <div class="ex-soon" style="padding:14px 12px;gap:6px">
            <span class="ex-badge">${lb.badge}</span>
            <div style="font-size:14px;font-weight:800;color:#fff;white-space:nowrap">${lb.achTitle}</div>
            <div style="font-size:11.5px;font-weight:700;color:#fde68a;white-space:nowrap">${lb.achLead}</div>
            <div style="font-size:10.5px;color:#cbd5e1;line-height:1.5">${lb.achDesc}</div>
            ${statBar}
          </div>
        </div>
      </div>`;

    const tRank = document.getElementById('exTabRank');
    const tAch = document.getElementById('exTabAch');
    const pRank = document.getElementById('exPaneRank');
    const pAch = document.getElementById('exPaneAch');
    tRank.onclick = () => { tRank.classList.add('on'); tAch.classList.remove('on'); pRank.style.display = 'flex'; pAch.style.display = 'none'; };
    tAch.onclick = () => { tAch.classList.add('on'); tRank.classList.remove('on'); pAch.style.display = 'flex'; pRank.style.display = 'none'; };

    document.getElementById('modal').showModal();
  };
})();
