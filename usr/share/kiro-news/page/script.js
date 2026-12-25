(function(){
var d=document.documentElement,q=function(s,e){return Array.from((e||document).querySelectorAll(s));};
var FIRST=13,STEP=12,limit=FIRST,topic='all';
var menu=document.querySelector('details.lang'),older=document.querySelector('.older');
var cards=q('.card'),lists=q('.rss'),buttons=q('.filters button');
d.classList.add('js');

// Storage may be blocked on file:// pages; the page then simply forgets the choice.
function load(k){try{return localStorage.getItem('kiro-news-'+k);}catch(e){return null;}}
function save(k,v){try{localStorage.setItem('kiro-news-'+k,v);}catch(e){}}

// In each .tr group show the chosen language's child, else the English one.
function language(l){
  d.lang=l.replace('_','-');
  q('.tr').forEach(function(g){
    var c=q(':scope>[data-l]',g),has=c.some(function(e){return e.dataset.l===l;});
    c.forEach(function(e){e.hidden=e.dataset.l!==(has?l:'en');});
  });
  menu.querySelector('summary b').textContent=l.split('_')[0].toUpperCase();
  q('a[data-set]',menu).forEach(function(a){
    if(a.dataset.set===l)a.setAttribute('aria-current','true');else a.removeAttribute('aria-current');
  });
  q('time').forEach(function(t){
    var v=new Date(t.dateTime);if(isNaN(v))return;
    t.textContent=v.toLocaleDateString(d.lang,{day:'numeric',month:'long',year:'numeric',timeZone:'UTC'});
  });
}
function open(card,on){
  card.classList.toggle('open',on);
  card.querySelector('.more').setAttribute('aria-expanded',on);
  // links in the folded part must not take the keyboard focus
  card.querySelector('.text').inert=!on;
}
function show(){
  var n=0;
  cards.forEach(function(c){
    var fits=topic==='all'||c.dataset.topic===topic;
    if(fits)n++;
    c.hidden=!fits||n>limit;
    c.classList.toggle('lead',fits&&n===1);
  });
  older.hidden=n<=limit;
  lists.forEach(function(s){s.hidden=topic!=='all'&&s.dataset.topic!==topic;});
  buttons.forEach(function(b){b.setAttribute('aria-pressed',b.dataset.filter===topic);});
}

var lang=load('lang')||d.dataset.lang;
language(menu.querySelector('a[data-set="'+lang+'"]')?lang:d.dataset.lang);
cards.forEach(function(c){open(c,false);});

// a notification's link names the item after the #; a click on the toast writes it into the page
var focus=document.getElementById(location.hash.slice(1)||d.dataset.focus||'-'),kept=load('filter');
if(!focus&&buttons.some(function(b){return b.dataset.filter===kept;}))topic=kept;
if(focus&&focus.matches('.card')){limit=Math.max(limit,cards.indexOf(focus)+1);open(focus,true);}
show();
if(focus){
  focus.classList.add('focus');
  // the pictures above have a fixed shape, so this place does not move while they load
  if(cards.indexOf(focus)!==0)focus.scrollIntoView({block:'start'});
}

document.addEventListener('click',function(e){
  var a=e.target.closest('a[data-set]'),f=e.target.closest('[data-filter]'),c=e.target.closest('.card');
  if(a){e.preventDefault();language(a.dataset.set);menu.open=false;save('lang',a.dataset.set);return;}
  if(menu.open&&!menu.contains(e.target))menu.open=false;
  if(f){topic=f.dataset.filter;limit=FIRST;save('filter',topic);show();scrollTo(0,0);return;}
  if(e.target.closest('.older')){limit+=STEP;show();return;}
  if(!c||e.target.closest('a'))return;
  // the picture, the title and the button open a card; clicks in an open text are for reading and copying
  if(e.target.closest('.more')||e.target.closest('.pic')||e.target.closest('h2')||!c.classList.contains('open')){
    open(c,!c.classList.contains('open'));c.scrollIntoView({block:'nearest'});
  }
});
document.addEventListener('keydown',function(e){if(e.key==='Escape')menu.open=false;});
})();
