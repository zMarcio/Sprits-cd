"""Extrai sprites de atlas gerados e normaliza caixas transparentes, sem redesenhar a arte.
Requer Python/Pillow e ImageMagick 7. Arquivos prontos não dependem deste script.
"""
from pathlib import Path
import json,shutil,subprocess
from PIL import Image

BASE=Path(__file__).resolve().parents[1]
SETS={
 'biblioteca':(2,2,[('livro_biologia','Livro de Biologia'),('estetoscopio','Estetoscópio'),('vade_mecum','Vade Mecum'),('caneta','Caneta')]),
 'saude':(2,2,[('maca','Maçã'),('agua','Água'),('cha_camomila','Chá de Camomila'),('cartilha_saude_mental','Cartilha de Saúde Mental')]),
 'cultura':(2,2,[('xilogravura','Xilogravura'),('cordel','Cordel'),('sanfona','Sanfona'),('zabumba','Zabumba')]),
 'geral_enade':(3,1,[('bolsa_reutilizavel','Bolsa reutilizável'),('bloco_anotacoes','Bloco de anotações'),('guia_festival','Guia do Festival')]),
 'kits_01':(2,2,[('kit_medicina','Kit de Medicina'),('kit_direito','Kit de Direito'),('combo_energia','Combo Energia'),('kit_antiestresse','Kit Antiestresse')]),
 'kits_02':(3,1,[('varal_cordel','Varal de Cordel'),('trio_forro','Trio de Forró'),('kit_preparacao_enade_proposta','Kit de preparação para o ENADE — proposta visual')]),
}

def main():
 sources=json.loads((BASE/'fontes/geracoes.json').read_text())
 items=[]
 for group,(cols,rows,names) in SETS.items():
  source=BASE/'fontes'/sources[group]['arquivo']
  im=Image.open(source);assert im.mode=='RGBA',(group,im.mode)
  width,height=im.size
  for n,(ident,name) in enumerate(names):
   col,row=n%cols,n//cols
   cell=(round(col*width/cols),round(row*height/rows),round((col+1)*width/cols),round((row+1)*height/rows))
   alpha=im.getchannel('A').crop(cell)
   box=alpha.point(lambda v:255 if v>100 else 0).getbbox()
   assert box, (group,ident,'Célula sem sprite')
   x=max(cell[0],cell[0]+box[0]-5);y=max(cell[1],cell[1]+box[1]-5)
   x2=min(cell[2],cell[0]+box[2]+5);y2=min(cell[3],cell[1]+box[3]+5)
   category='kits' if group.startswith('kits_') else 'componentes'
   dest=BASE/category/(ident+'.png');dest.parent.mkdir(exist_ok=True)
   subprocess.run(['magick',str(source),'-crop',f'{x2-x}x{y2-y}+{x}+{y}','+repage','-filter','point','-resize','104x104','-gravity','center','-background','none','-extent','128x128','-depth','8','PNG32:'+str(dest)],check=True)
   items.append(dict(id=ident,nome=name,categoria=category,arquivo=str(dest.relative_to(BASE)),dimensoes=[128,128],grupo=group,fonte=str(source.relative_to(BASE)),recorte=[x,y,x2-x,y2-y],status='proposta_visual_receita_pendente' if ident.endswith('_proposta') else 'arte_inicial',nota='Ilustração neutra de mapa; nome mantido até decisão sobre guia de preparação ENADE.' if ident=='guia_festival' else ''))
 (BASE/'itens_manifest.json').write_text(json.dumps(items,ensure_ascii=False,indent=2)+'\n')
 print(len(items),'sprites individuais preparados.')

if __name__=='__main__':main()
