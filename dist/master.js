// Contrato substituível: o mestre sugere uma intenção; somente o motor altera estado.
export class SimulatedMaster {
 async interpret(text,state,available){
 const t=text.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();
 const patterns={
 altarInvestigate:/investig|vestig|procur|observar/,altarReligion:/religiao|inscri|sagrad|rito/,orlanThreat:/ameac|intimid|pression/,orlanPersuade:/persuad|convenc|pedir ajuda/,intimidate:/intimid|ameac|exig|pression/,deceive:/ment|fing|engan|manipul/,persuade:/persuad|convenc/,insight:/intuic|reacao|expressao/,religion:/religiao|simbolo|rito/,church:/igreja|capela/,orlanTalk:/orlan|sacerdote/,attack:/atac|golpea|espada|adaga|flecha/,special:/habilidade|magia|poderoso|furtivo|arcana|marcado/,defend:/defend|defesa|escudo/,potion:/pocao|curar|beber/,flee:/fug|escap|recuar/,talk:/convers|fal|pergunt|estalajadeira|mira/,investigate:/mural|aviso|anotacao|investig/,forest:/floresta|bosque|trilha/,tracks:/pegada|rastre|examinar/,sneak:/silenc|furtiv|escond|contorn/,fight:/ro snado|rosnado|criatura|lobo|sentinela|lutar|atac/,rune:/runa|altar|decifr|reliquia/,ruins:/torre|ruina/,ending:/entreg|recompensa|retornar a vila/,tavern:/voltar|estalagem|vila/,rest:/descans|dormir|repous/
 };
 const allowed=new Set(available.map(x=>x[0]));if(!state.enemy){allowed.add('potion');if(['tavern','ending'].includes(state.scene))allowed.add('rest');}
 const exact=available.find(([id,label])=>t===label.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase());
 return {action:exact?.[0]||Object.keys(patterns).find(id=>allowed.has(id)&&patterns[id].test(t))||'unknown',mode:'simulated'};
 }
}
// Integração futura: implementar interpret(text, state, available) e retornar {action}.
// O backend de IA deve validar ações contra available e guardar as chaves no servidor.
export const master = new SimulatedMaster();
