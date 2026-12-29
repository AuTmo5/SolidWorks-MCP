"""Collect package metadata and upstream license/notice texts for the built MCP runtime."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import os
import urllib.request
import xml.etree.ElementTree as ET

parser=argparse.ArgumentParser()
parser.add_argument("--reuse-verified-license-docs",action="store_true")
args=parser.parse_args()
root=Path(__file__).resolve().parents[1]
cache=Path(os.environ.get('NUGET_PACKAGES',str(Path.home()/'.nuget/packages')))
deps=json.loads((root/'plugins/auto-solidworks/runtime/mcp/AutoSolidWorks.ModelingMcp.deps.json').read_text(encoding='utf-8'))
target=root/'third-party'
target.mkdir(exist_ok=True)
entries=[]
for identity, spec in sorted(deps['libraries'].items()):
    if spec['type']!='package':continue
    package,version=identity.split('/')
    xml=ET.parse(cache/identity.lower()/(package.lower()+'.nuspec'))
    metadata={e.tag.split('}')[-1]:(e.text or '').strip() for e in xml.iter()}
    entries.append(dict(package=package,version=version,license=metadata.get('license',''),
                        copyright=metadata.get('copyright',''),project=metadata.get('projectUrl','')))

sources=[
    ('dotnet/runtime','LICENSE.TXT','dotnet-LICENSE.txt'),
    ('dotnet/runtime','THIRD-PARTY-NOTICES.TXT','dotnet-NOTICES.txt'),
    ('modelcontextprotocol/csharp-sdk','LICENSE','mcp-LICENSE.txt'),
    ('modelcontextprotocol/csharp-sdk','THIRD-PARTY-NOTICES.txt','mcp-NOTICES.txt'),
    ('UglyToad/PdfPig','LICENSE','pdfpig-LICENSE.txt'),
    ('UglyToad/PdfPig','NOTICES.txt','pdfpig-NOTICES.txt'),
]
documents=[]
previous=json.loads((target/'dependencies.json').read_text(encoding='utf-8')) if (target/'dependencies.json').is_file() else {'license_documents': []}
previous_docs={d['file']:d for d in previous.get('license_documents',[])}
for repo,path,filename in sources:
    local=target/filename
    if args.reuse_verified_license_docs:
        # Package versions change more often than their upstream project licenses. Reuse
        # only a snapshot whose original pinned Git SHA and local content hash both verify.
        record=previous_docs.get(filename)
        if not record or not local.is_file() or hashlib.sha256(local.read_bytes()).hexdigest()!=record['sha256']:
            raise SystemExit(f'No intact, previously pinned license snapshot: {filename}')
        documents.append(record)
        continue
    request=urllib.request.Request(
        f'https://api.github.com/repos/{repo}/contents/{path}',
        headers={'Accept':'application/vnd.github+json','User-Agent':'Auto-SolidWorks-Third-Party-Notice-Generator'})
    with urllib.request.urlopen(request,timeout=30) as response:
        data=json.loads(response.read())
    content=base64.b64decode(data['content'])
    local.write_bytes(content)
    documents.append(dict(file=filename,source=data['html_url'],git_blob=data['sha'],sha256=hashlib.sha256(content).hexdigest()))
(target/'dependencies.json').write_text(json.dumps(dict(packages=entries,license_documents=documents),ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
lines=['# Third-party notices','',
       'This fork is based on [Auto SolidWorks v1222](https://github.com/qdaia/Auto-SolidWorks/tree/f88c49a3117bf926c50825c9b77d6d1302253462) under the MIT license. The included [Curves Workbench](plugins/auto-solidworks/surface/CurvesWB/README.md) retains its own LGPL-2.1-or-later license. See `third-party/dependencies.json` for package versions and license sources.',
       '', '| Package | Version | License | Copyright |','|---|---|---|---|']
lines += [f"| {e['package']} | {e['version']} | {e['license']} | {e['copyright']} |" for e in entries]
lines += ['', '## License texts','']+[f"- [{d['file']}](third-party/{d['file']})" for d in documents]
lines += ['', '## External local dependencies','',
          'SolidWorks and its interop assemblies are external proprietary dependencies. The public ZIP does not redistribute them. The installer copies the required interop assemblies from the user\'s own local SolidWorks installation.',
          '', '.NET 10 is shipped self-contained for win-x64; Poppler for optional PDF rasterization can be installed separately.',
          '', 'Dependency versions and license-document provenance are recorded in [dependencies.json](third-party/dependencies.json).']
(root/'THIRD_PARTY_NOTICES.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
print(json.dumps(dict(packages=len(entries),license_documents=len(documents))))
