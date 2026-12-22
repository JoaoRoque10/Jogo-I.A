import {classes,mod,signed,createCharacter,add,keys} from './engine.js';
export const skills={
 Atletismo:'FOR',Acrobacia:'DES',Furtividade:'DES','Prestidigitação':'DES',Arcana:'INT','História':'INT','Investigação':'INT','Natureza':'INT','Religião':'INT','Intuição':'SAB','Medicina':'SAB','Percepção':'SAB','Sobrevivência':'SAB','Lidar com animais':'SAB','Enganação':'CAR','Intimidação':'CAR','Persuasão':'CAR','Atuação':'CAR'
};
const defaults={Guerreiro:['Atletismo','Intimidação'],Ladino:['Furtividade','Enganação','Acrobacia','Prestidigitação'],Mago:['Arcana','Investigação'],Guardião:['Percepção','Sobrevivência','Natureza']};
export const talents={'Presença ameaçadora':{skill:'Intimidação',desc:'+2 em Intimidação'},'Língua afiada':{skill:'Enganação',desc:'+2 em Enganação'},'Passos leves':{skill:'Furtividade',desc:'+2 em Furtividade'},'Estudioso dos ritos':{skill:'Religião',desc:'+2 em Religião'},'Mestre de armas de haste':{desc:'Quando empunha lança, +1 de dano (regra simplificada).'}};
export const npcData={mira:{name:'Mira',role:'Estalajadeira',place:'Estalagem do Corvo',description:'Pragmática, preocupada com o desaparecimento dos viajantes.'},orlan:{name:'Irmão Orlan',role:'Sacerdote',place:'Capela das Cinzas',description:'Um sacerdote reservado que guarda relatos sobre a antiga vigília.'}};
export const impressions=['Não definida','Amigável','Interessante','Indiferente','Desconfiança','Repulsa','Hostilidade'];
export const proficiency=s=>2+Math.floor((s.level-1)/4);
export function ensure(s){
 if(!Array.isArray(s.proficiencies))s.proficiencies=[...(defaults[s.cls]||[])];
 if(!Array.isArray(s.talents))s.talents=[];
 if(!s.npcs)s.npcs={};
 if(!s.npcs.mira)meet(s,'mira');
 if(!s.gear){let c=classes[s.cls];s.gear=[{id:'main',name:c.weapon,kind:'weapon',die:c.die,attr:c.attr},{id:'side',name:'Adaga de viagem',kind:'weapon',die:4,attr:'DES'},{id:'armor',name:'Armadura de viagem',kind:'armor',ac:s.ac},{id:'light',name:'Gibão de couro',kind:'armor',ac:12}];s.equipped={weapon:'main',armor:'armor'};}
 if(!Number.isFinite(s.advancePoints))s.advancePoints=0;
 if(!Array.isArray(s.spells))s.spells=[];
 if(!s.npcAttempts)s.npcAttempts={};
 return s;
}
export function skillBonus(s,skill){return mod(s.stats[skills[skill]])+(s.proficiencies?.includes(skill)?proficiency(s):0)+(s.talents||[]).filter(t=>talents[t]?.skill===skill).length*2;}
export function meet(s,id){s.npcs??={};if(!s.npcs[id])s.npcs[id]={affinity:0,impression:'Não definida',notes:'',seenAt:npcData[id].place,events:['Primeiro encontro em '+npcData[id].place+'.']};return s.npcs[id];}
export function relation(s,id,delta,event){const n=meet(s,id);n.affinity=Math.max(-100,Math.min(100,n.affinity+delta));n.events.push(event);if(n.events.length>30)n.events.shift();}
export function attitude(n){return n.affinity>=40?'Aliado':n.affinity>=15?'Amigável':n.affinity<=-40?'Hostil':n.affinity<=-15?'Desconfiado':'Neutro';}
export function weapon(s){return s.gear.find(g=>g.id===s.equipped.weapon)||s.gear[0];}
export function equip(s,id){if(s.enemy||s.hp<=0)return false;const g=s.gear.find(g=>g.id===id);if(!g)return false;s.equipped[g.kind]=id;if(g.kind==='armor')s.ac=g.ac;add(s,'Equipou '+g.name+'.','system');return true;}
export const levelCost=s=>s.level*100;
export function levelUp(s){if(s.hp<=0||s.enemy||s.xp<levelCost(s))return false;s.xp-=levelCost(s);s.level++;s.maxHp+=4;s.hp=Math.min(s.maxHp,s.hp+4);s.focus=2;s.advancePoints++;add(s,'Nível '+s.level+' alcançado! +4 PV e 1 ponto de evolução.','system');return true;}
export function advance(s,type,key){if(s.hp<=0||s.enemy||s.advancePoints<1)return false;if(type==='attribute'&&keys.includes(key)&&s.stats[key]<20)s.stats[key]++;else if(type==='skill'&&skills[key]&&!s.proficiencies.includes(key))s.proficiencies.push(key);else if(type==='talent'&&talents[key]&&!s.talents.includes(key))s.talents.push(key);else return false;s.advancePoints--;add(s,'Evolução: '+key+'.','system');return true;}
export function createAstolfo(){
 const s=ensure(createCharacter('Astolfo','Draconato','Guerreiro','Guerreiro místico. Sobreviveu à captura pelos cultistas do Vórtice, carrega a lança Cauda do Abismo; acredita que a lança tem origem divina. Prioriza intimidação e manipulação.'));
 Object.assign(s,{level:5,hp:36,maxHp:36,ac:16,xp:430,gold:15,focus:2,preset:true,subclass:'Guerreiro místico',stats:{FOR:18,DES:8,CON:14,INT:12,SAB:10,CAR:14},proficiencies:['Atletismo','Intimidação','Enganação'],talents:['Mestre de armas de haste'],spells:['Absorção elemental','Barreira mística','Vigor temporário','Impacto sonoro']});
 s.gear=[{id:'main',name:'Cauda do Abismo',kind:'weapon',die:10,attr:'FOR',haste:true},{id:'side',name:'Adaga de viagem',kind:'weapon',die:4,attr:'DES'},{id:'armor',name:'Armadura do Cavaleiro',kind:'armor',ac:16},{id:'light',name:'Gibão de couro',kind:'armor',ac:12}];s.equipped={weapon:'main',armor:'armor'};
 add(s,'Ficha de teste: nível, FOR, CA, lança e magias têm como referência o personagem original; demais atributos, PV máximos, XP, proficiências e ouro são parâmetros provisórios.','system');return s;
}
export const checks={
 altarInvestigate:{skill:'Investigação',dc:12},altarReligion:{skill:'Religião',dc:12},investigate:{skill:'Investigação',dc:11},tracks:{skill:'Sobrevivência',dc:12},sneak:{skill:'Furtividade',dc:13},flee:{skill:'Acrobacia',dc:12},
 intimidate:{skill:'Intimidação',dc:12},deceive:{skill:'Enganação',dc:13},persuade:{skill:'Persuasão',dc:12},insight:{skill:'Intuição',dc:12},religion:{skill:'Religião',dc:12},orlanThreat:{skill:'Intimidação',dc:14},orlanPersuade:{skill:'Persuasão',dc:12},
 rune:{skill:'Arcana',dc:s=>s.flags.clue?9:14}
};
export function actionCheck(s,id){if(id==='rune'&&s.flags.ruinClear)return null;let c=checks[id];if(!c)return null;let dc=typeof c.dc==='function'?c.dc(s):c.dc;return {skill:c.skill,dc,bonus:skillBonus(s,c.skill),attribute:skills[c.skill]};}
