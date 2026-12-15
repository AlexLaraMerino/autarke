"""Interactive fictional-only M5 recovery, independent of the Rust engine."""
import argparse
import getpass
from pathlib import Path
import sys
import warnings

sys.path.insert(0,str(Path(__file__).resolve().parent/'reference/python'))
import sovereign


class RecoveryArgumentParser(argparse.ArgumentParser):
    def error(self, _message):
        self.exit(2, 'Invalid options. Use --help. / Opciones inválidas. Usa --help.\n')


def main():
    parser=RecoveryArgumentParser(description='Autarké sovereign recovery / Recuperación soberana Autarké')
    parser.add_argument('--lang',choices=['en','es'],default='es')
    args=parser.parse_args()

    def t(en,es):
        return es if args.lang=='es' else en

    if not all(stream.isatty() for stream in (sys.stdin,sys.stdout,sys.stderr)):
        print(t('An interactive terminal is required.','Se requiere un terminal interactivo.'),file=sys.stderr)
        return 2
    print(t('Experimental. Fictional data only. Use a trusted offline machine.','Experimental. Solo datos ficticios. Usa un equipo offline de confianza.'))
    try:
        count=int(input(t('Number of files (1, 2 or 3): ','Número de archivos (1, 2 o 3): ')))
        if count not in (1,2,3):
            raise ValueError('count')
        parts=[]
        limit=sovereign.MAX_ENVELOPE+(65 if count>1 else 0)
        for number in range(1,count+1):
            path=Path(input(t(f'Path {number}: ',f'Ruta {number}: '))).expanduser()
            if not path.is_file() or path.stat().st_size>limit:
                raise ValueError('file')
            with path.open('rb') as handle:
                part=handle.read(limit+1)
            if len(part)>limit:
                raise ValueError('size')
            parts.append(part)
        blob=parts[0] if count==1 else sovereign.join(parts)
        sovereign.structure(blob,1)
        print(t('Structure checked. Authentication still required.','Estructura comprobada. Falta autenticar.'))
        with warnings.catch_warnings():
            warnings.simplefilter('error',getpass.GetPassWarning)
            phrase=getpass.getpass(t('Fictional 24 words: ','24 palabras ficticias: '),stream=sys.stderr)
        body,events=sovereign.recover_backup(blob,phrase)
        phrase=None
        print(t('Cryptographic recovery verified. This may be an older backup.','Recuperación criptográfica comprobada. Puede ser un respaldo antiguo.'))
        print(t('Credentials','Credenciales'),len(body['vault']['credentials']))
        print(t('Authenticated historical events','Eventos históricos autenticados'),len(events))
        print(t('Backup Unix timestamp','Fecha Unix del respaldo'),body['created'])
        answer=input(t('Type SHOW to display recovered JSON in this terminal, where scrollback may retain it: ','Escribe MOSTRAR para ver el JSON recuperado en este terminal. El historial puede conservarlo: '))
        if answer==t('SHOW','MOSTRAR'):
            # ASCII escapes also keep embedded terminal controls and bidi text inert.
            import json
            print(json.dumps({'backup':body,'events':events},ensure_ascii=True,indent=2))
        return 0
    except (Exception, KeyboardInterrupt):
        print(t('Recovery did not complete. Check the files, seed and format. No data was exported.','Recuperación no completada. Comprueba archivos, frase y formato. No se exportaron datos.'),file=sys.stderr)
        return 1


if __name__=='__main__':
    raise SystemExit(main())
