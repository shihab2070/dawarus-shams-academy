(() => {
"use strict";
const db=window.db;if(!db)return;
const setText=(el,bn,en)=>{if(!el)return;el.dataset.cmsBn=String(bn??"");el.dataset.cmsEn=String(en||bn||"");const lang=localStorage.getItem("academy-lang")||"bn";el.textContent=lang==="en"?el.dataset.cmsEn:el.dataset.cmsBn;};
async function apply(){try{const {data,error}=await db.from("site_settings").select("settings").eq("id",1).maybeSingle();if(error||!data?.settings)return;const s=data.settings;
document.querySelectorAll(".hero-content h2").forEach(el=>setText(el,s.hero_bn||s.site_name_bn,s.hero_en||s.site_name_en));
document.querySelectorAll(".hero-content p").forEach(el=>setText(el,s.hero_text_bn,s.hero_text_en));
document.querySelectorAll(".marquee-text").forEach(el=>{setText(el,s.ticker_bn,s.ticker_en);const box=el.closest(".running-text-container");if(box)box.hidden=s.ticker_enabled===false;});
const stats=document.querySelectorAll(".stats-grid .stat-card h3");if(stats[0])setText(stats[0],s.students_bn,s.students_en);if(stats[1])setText(stats[1],s.teachers_bn,s.teachers_en);if(stats[2])setText(stats[2],s.rooms_bn,s.rooms_en);
document.documentElement.style.setProperty("--primary-light",s.accent_color||"#0b845c");document.documentElement.style.setProperty("--primary-dark",s.primary_color||"#075b43");
document.querySelectorAll("img.logo").forEach(img=>{if(s.logo_url)img.src=s.logo_url;});
Array.from(document.querySelectorAll("a")).forEach(a=>{if(a.href.startsWith("tel:")&&s.phone)a.href="tel:"+s.phone.replace(/[^+0-9]/g,"");if(a.href.startsWith("mailto:")&&s.email)a.href="mailto:"+s.email;});
document.querySelectorAll("footer p").forEach(el=>{if(/দাউয়ারুস শাম্স|Dawarus Shams/i.test(el.textContent))setText(el,s.site_name_bn+"। সর্বস্বত্ব সংরক্ষিত।","© "+s.site_name_en+". All rights reserved.");});
}catch(e){console.warn("Website CMS settings unavailable",e);}}
document.addEventListener("DOMContentLoaded",apply);
})();