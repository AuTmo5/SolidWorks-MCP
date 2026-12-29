# Third-party notices

This fork is based on [Auto SolidWorks v1222](https://github.com/qdaia/Auto-SolidWorks/tree/f88c49a3117bf926c50825c9b77d6d1302253462) under the MIT license. The included [Curves Workbench](plugins/auto-solidworks/surface/CurvesWB/README.md) retains its own LGPL-2.1-or-later license. See `third-party/dependencies.json` for package versions and license sources.

| Package | Version | License | Copyright |
|---|---|---|---|
| Microsoft.Extensions.AI.Abstractions | 11.1.0 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Caching.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.Binder | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.CommandLine | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.EnvironmentVariables | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.FileExtensions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.Json | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration.UserSecrets | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Configuration | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.DependencyInjection.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.DependencyInjection | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Diagnostics.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Diagnostics | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.FileProviders.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.FileProviders.Physical | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.FileSystemGlobbing | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Hosting.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Hosting | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging.Abstractions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging.Configuration | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging.Console | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging.Debug | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging.EventLog | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging.EventSource | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Logging | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Options.ConfigurationExtensions | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Options | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| Microsoft.Extensions.Primitives | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| ModelContextProtocol.Core | 2.5.0 | Apache-2.0 | © Model Context Protocol a Series of LF Projects, LLC. |
| ModelContextProtocol | 2.5.0 | Apache-2.0 | © Model Context Protocol a Series of LF Projects, LLC. |
| PdfPig | 0.1.16 | Apache-2.0 |  |
| System.Diagnostics.DiagnosticSource | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| System.Diagnostics.EventLog | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| System.IO.Pipelines | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| System.Text.Encodings.Web | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |
| System.Text.Json | 11.0.1 | MIT | © Microsoft Corporation. All rights reserved. |

## License texts

- [dotnet-LICENSE.txt](third-party/dotnet-LICENSE.txt)
- [dotnet-NOTICES.txt](third-party/dotnet-NOTICES.txt)
- [mcp-LICENSE.txt](third-party/mcp-LICENSE.txt)
- [mcp-NOTICES.txt](third-party/mcp-NOTICES.txt)
- [pdfpig-LICENSE.txt](third-party/pdfpig-LICENSE.txt)
- [pdfpig-NOTICES.txt](third-party/pdfpig-NOTICES.txt)

## External local dependencies

SolidWorks and its interop assemblies are external proprietary dependencies. The public ZIP does not redistribute them. The installer copies the required interop assemblies from the user's own local SolidWorks installation.

.NET 10 is shipped self-contained for win-x64; Poppler for optional PDF rasterization can be installed separately.

Dependency versions and license-document provenance are recorded in [dependencies.json](third-party/dependencies.json).
