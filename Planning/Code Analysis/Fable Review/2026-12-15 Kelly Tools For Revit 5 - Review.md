# Kelly Tools For Revit, Major Version 5: review for faster, better, stronger (2026-12-15)

Scope: Kelly-Windows-Data-v3, Kelly-Windows-Data-Csv, Kelly-Windows-v3, Kelly-Domain, Kelly-Revit-Logic-v5, Kelly-Revit-UI, Kelly-Revit-v5 (branch `develop`), read only. Nothing was built, run or tested, so every statement about run-time behaviour is marked **to verify** with the check that settles it.

Method: the startup path, the document event handlers, the auto updater path, `OperationService`, the Kelly Assigners pane and the ribbon Assigner combo boxes were read whole; the rest was sampled with pattern searches (threads, `Idling`, raw transactions, catch-all blocks, document-wide collectors, linear scans over the data files). The findings below are not in `open-issues-major-version-5.md`; where one touches a filed issue the issue is named.

Clean results worth knowing: no `Task.Run`, `async void`, thread or `BackgroundWorker` touches the Revit API anywhere in the six repositories; both modeless surfaces (`DocumentRequestQueue`, `AssignerRequestDispatcher`) go through `ExternalEvent`; `OperationService.Run` rolls back on an exception and reports a commit Revit rolled back; the data folder checks SHA-256 and row count per file and rejects file names outside the folder.

## Ranked summary

| ID | Category | Title | Effort | Risk |
|---|---|---|---|---|
| F1 | Stronger | A cancelled close removes the document's updater bindings: the auto updaters stop silently | 2 | Medium |
| F2 | Better | A project created from a template gets no auto updaters, no "KTR - 3D" view and no ribbon values until it is closed and reopened | 2 | Medium |
| F3 | Better | Opening a project without a (known) fabrication configuration raises an error dialog and leaves four combo boxes unfilled | 1 | Low |
| F4 | Better | The family revision is stamped after the save: the file on disk never holds its own stamp and the family is left modified | 2 | Medium |
| F5 | Faster | Three updater data models scan 10,284 components and up to 181,440 products per element | 2 | Low |
| F6 | Faster | The raycast view and intersector caches compare `Document` wrappers by reference, so they probably never hit | 1 | Low |
| F7 | Faster | Opening a project scans the whole model at least eight times and builds the service list seven times | 4 | Medium |
| F8 | Faster | `RibbonComboBox.AddItem` re-reads every combo box member for each item added (quadratic) | 1 | Low |
| F9 | Better | The "Fabrication Service Name Issue" prompt repeats on every cache instance | 1 | Low |
| F10 | Better | Every project that is not a Kelly project shows the full missing shared parameter list on open | 1 | Low |
| F11 | Faster | The service updater runs a material collector and a linear service search per element | 1 | Low |
| F12 | Stronger | The Kelly Assigners pane updater is registered for every document and triggered by every added element | 2 | Medium |
| F13 | Stronger | The pane's row order is stored in a shared `DataStorage` element of a workshared model | 2 | Medium |
| F14 | Stronger | The add-in takes over Serilog's process-wide static logger | 2 | Medium |
| F15 | Stronger | A failed Telerik licence check shows the licence token and asks for a screenshot | 1 | Low |
| F16 | Stronger | `OnStartup` returns `Result.Failed` after the services started, without stopping them | 1 | Low |
| F17 | Faster | Startup reads each data file twice, one after the other, on the user interface thread | 2 | Low |
| F18 | Faster | Every definition lookup by name walks the service registry with LINQ | 1 | Low |

---

## Findings

### F1 (Stronger): a cancelled close removes the document's updater bindings

**Where**

- `Kelly-Revit-Logic-v5/src/Documents/DocumentClosingEventHandler.cs:26`: `autoUpdaterControl?.ReleaseDocument(args.Document);`
- `Kelly-Revit-Logic-v5/src/Updaters/AutoUpdater.cs:58-61`: `if (!DocumentBindings.TryGetValue(KeyOf(document), out var binding)) { return; }`
- `Kelly-Revit-Logic-v5/src/Updaters/AutoUpdaterManager.cs:91-94`: `foreach (var updater in Updaters) { updater.RemoveDocument(document); }`
- `Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerDockablePane.cs:63`: `ControlledApplication.DocumentClosing += OnDocumentClosing;`

**What happens.** `DocumentClosing` is raised before Revit knows the document will close. When the user answers Cancel to "Do you want to save changes?", or another add-in cancels the event, the document stays open, but all fifteen updaters have already dropped their binding for it. From then on `AutoUpdater.Execute` returns at line 60 for that document without a log line. New and changed elements get no service, size, material, gauge, weld, end preparation or support values for the rest of the session. Nothing rebinds: `RegisterForDocument` is called only from `DocumentOpened`. The pane handler clears the pane's project state the same way.

**Effect.** Missing or stale JHK values in the model, with no message. This matches the symptom of [KTR5-3142](https://linear.app/jhkelly-ktr/issue/KTR5-3142) ("Auto Updaters: they sometimes stop working during a session") and is a likely cause of it. [KTRL5-252](https://linear.app/jhkelly-ktr/issue/KTRL5-252) covers the settings files deleted on Closing; it does not name the bindings.

**Fix.** In `DocumentClosing` only remember the document (`args.DocumentId` mapped to the binding key). Release the bindings, delete the settings files and clear the pane in `DocumentClosed`, and only when `args.Status == RevitAPIEventStatus.Succeeded` (`DocumentClosedEventArgs.DocumentId` identifies it). As a second guard, make `AutoUpdater.Execute` write one `UpdaterFailureLog` line when it is called for a document it has no binding for, so the state is never silent again.

**To verify.** Open a Kelly project, change something, close the document, answer Cancel at the save prompt, then place a fabrication pipe: JHK Service Signature and JHK Size stay empty. An in-Revit test can call `DocumentClosingEventHandler.Execute` and then assert the binding still resolves.

**Effort** 2. **Risk** Medium (document identity between the two events).

### F2 (Better): a project created from a template is never registered

**Where**

- `Kelly-Revit-v5/src/Services/EventService.cs:32`: `ControlledApplication.DocumentCreated += LogOnly;` (and line 39, `DocumentSavedAs += LogOnly;`)
- `Kelly-Revit-Logic-v5/src/Documents/DocumentOpenedEventHandler.cs:5`: "A newly created document does not raise it."
- `Kelly-Revit-v5/modules/Trade.All/Commands/Assigners/AssignerComboBoxPopulator.cs:29`: `ControlledApplication.DocumentOpened += OnDocumentOpened;`

**What happens.** `RegisterForDocument`, `EnsureAddInViewsAreSetUp`, the missing shared parameter check and the ribbon Assigner combo box fill all run only from `DocumentOpened`. A project started with New from the Kelly template is a Kelly project (it has JHK Project Number) but raises `DocumentCreated`, which only logs. Until the user closes and reopens it there are no auto updaters, no "KTR - 3D" view (so `DistanceToStructureAbove` throws "A 'View3D' could not be found"), and the ribbon combo boxes hold only their header items.

**Effect.** Everything modelled in the first session of a new project misses the updater values, with no warning. It is a second plausible source of [KTR5-3142](https://linear.app/jhkelly-ktr/issue/KTR5-3142).

**Fix.** Give `DocumentCreated` a handler that runs the same `DocumentOpenedEventHandler.Execute(Document, RevitAPIEventStatus, ...)` overload (it already takes the document and a status, not the event arguments), and have `AssignerComboBoxPopulator` subscribe to `DocumentCreated` as well. Check `document.IsModifiable`/`IsReadOnly` before `EnsureAddInViewsAreSetUp`, because `DocumentCreated` can arrive while Revit still holds a transaction.

**To verify.** New project from the Kelly template; place a fabrication part; read JHK Service Signature. `UpdaterRegistry.GetRegisteredUpdaterInfos(document)` (the Auto Updaters Registered At Document report) shows no Kelly updater.

**Effort** 2. **Risk** Medium (view creation during `DocumentCreated`; fall back to the first `ViewActivated` if a transaction cannot start).

### F3 (Better): a project without a known fabrication configuration breaks the combo box fill

**Where**

- `Kelly-Revit-Logic-v5/src/Caches/SystemDocumentCache.cs:48`: `FabricationConfiguration.GetFabricationConfiguration(Document).GetFabricationConfigurationInfo().GUID;`
- `Kelly-Domain/src/Projects/ProjectSystemQueries.cs:23-26`: `throw new InvalidOperationException($"The data files have no fabrication configuration with the GUID ...")`
- `Kelly-Revit-v5/modules/Trade.All/Commands/Assigners/AssignerComboBoxPopulator.cs:46-51` (the loop) and `:66` (only family documents are skipped)
- `Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerValueReader.cs:40`: `new SystemDocumentCache(document, DataFiles.Store)`

**What happens.** `GetFabricationConfiguration` returns `null` for a project with no fabrication configuration (an architect's or structural model, a vendor model, a Revit sample). `DocumentExtensions.GetFabricationServices` guards that (`if (fabricationConfiguration == null)`), `SystemDocumentCache.GetProjectSystems` does not: it throws `NullReferenceException`. A project whose configuration GUID is not in `Configuration.csv` throws `InvalidOperationException` at the next line. `AssignerComboBoxPopulator` has no Kelly project check, so on every such open the user gets the "JH Kelly Exception Handler" dialog, and because the System combo box is second in the list, Detailing Package, Line Number, Spool Number and Module Number are never filled. The pane repeats the error through `AssignerValueReader.Read` every time such a project becomes active (`AssignerDockablePane.cs:119`).

**Fix.** In `SystemDocumentCache.GetProjectSystems` return an empty list when the configuration is `null` or `store.FindConfiguration` finds none (the service-matched systems still load). In `AssignerComboBoxPopulator.OnDocumentOpened` and `AssignerDockablePane.OnViewActivated`, skip a document that is not a Kelly project (`IsKellyProject`), and fill each combo box in its own try block so one failure does not stop the others.

**To verify.** Open any project without a fabrication configuration with the add-in loaded.

**Effort** 1. **Risk** Low.

### F4 (Better): the family revision is stamped after the save

**Where**

- `Kelly-Revit-Logic-v5/src/Documents/DocumentSavedEventHandler.cs:27`: `args.Document.StampFamilyRevision();` (inside the `DocumentSaved` handler)
- `Kelly-Revit-Logic-v5/src/Documents/DocumentExtensions.cs:1483-1516`: a transaction group that adds three shared parameters and sets them on every family type
- `Kelly-Revit-v5/src/Services/EventService.cs:39`: `DocumentSavedAs += LogOnly;`
- `Kelly-Revit-Logic-v5/Changelog.md:113`: "The family revision is still stamped after the save, not before it."

**What happens.** The stamp (date, time, user) is written into the family after Revit wrote the file. So the `.rfa` on disk holds the stamp of the previous save, or none after the first save; the open family is modified again, so closing it asks to save, and saving stamps it again. The first save of a new family raises `DocumentSavedAs`, which only logs, so a family saved once has no revision at all. A family loaded into a project straight after Save carries a stamp the file does not have.

**Effect.** Family QC data that is always one save behind, and a save prompt on every close of a JHK family. The Changelog lists it as known and unchanged; no open issue covers it ([KTRL5-185](https://linear.app/jhkelly-ktr/issue/KTRL5-185) and [KTRL5-257](https://linear.app/jhkelly-ktr/issue/KTRL5-257) are about failed and cancelled saves).

**Fix.** Stamp in `DocumentSaving` and `DocumentSavingAs` (both allow modifying the document being saved, and both precede the write). Keep `StampsFamilyRevision` as the rule, without the status test, since a save that fails afterwards leaves only an unsaved stamp. If stamping in the Saving events proves impossible for a family, say so in the XML docs and stop marking the document modified (skip the write when the three values already equal today's user and date).

**To verify.** Save a JHK family, close without saving again, reopen, read the three revision parameters: they hold the earlier save's values.

**Effort** 2. **Risk** Medium (transactions inside `DocumentSaving`; an in-Revit test is needed).

### F5 (Faster): per-element linear scans of the component and product data

**Where**

- `Kelly-Domain/src/Data/DataFiles.cs:51`: `return Components.FirstOrDefault(component => component.Id == id);`
- `Kelly-Domain/src/Products/ProductTools.cs:17`: `var product = products.FirstOrDefault(p => productCode.Value == p.ProductCode);`
- Callers, once per element: `Kelly-Revit-Logic-v5/src/Updaters/ElementDataModels/MaterialElementDataModel.cs:20`, `ScheduleGaugeElementDataModel.cs:14`, `SizeElementDataModel.cs:71` and `:80` (`ProductTools.GetSizeByProductCode(DataFiles.Products, ProductCode)`)
- `MaterialElementDataModel.cs:49`: `FabricationConfiguration.GetFabricationConfiguration(HostElement.Document)` per element

**What happens.** The installed data holds 10,284 components and 181,440 products (row counts of `ComponentAndLookupsView.csv` and `Product.csv`). Every element that the Material, Schedule Or Gauge and Size updaters process scans the component list from the start (three scans per element), and a component sized by product scans the product list with a string comparison per row; a product code that is not found scans all 181,440. Each `DataFiles.Components` read also goes through `ServiceProvider.GetService` (F18). These run inside the auto updaters on every added element and inside the manual update over the whole model. For 50,000 elements that is about 1.5 billion delegate calls for components alone.

**Fix.** Build the indexes once per load, where the lists are built: `ComponentCache.ById` (`Dictionary<int, Component>`) and `ProductCache.ByProductCode` (`Dictionary<string, Product>`, first row wins as `RecordIndex.FirstByKey` does elsewhere in `DataStore`). Point `DataFiles.FindComponent` at the index and add `DataFiles.FindProduct(string productCode)`; `ProductTools.GetSizeByProductCode` then takes the lookup instead of the list. Read the fabrication configuration once per batch in the element service, as `EndPreparationElementService.WriteValues` already does.

**To verify.** `StepTimingLogExtensions` around `ProcessDataModels` in `SizeElementService` for a manual update of a large project, before and after.

**Effort** 2. **Risk** Low (same first-match rule).

### F6 (Faster): the raycast caches compare `Document` objects by reference

**Where**

- `Kelly-Revit-Logic-v5/src/Geometry/CoordinateExtensions.cs:288`: `... _raycastIntersectorDocument.TryGetTarget(out var cachedDocument) && ReferenceEquals(cachedDocument, document) ...`
- `Kelly-Revit-Logic-v5/src/Geometry/CoordinateExtensions.cs:314`: the same test in `GetRaycastView3D`
- Callers that pass a fresh wrapper: `Kelly-Revit-Logic-v5/src/Supports/SuspendedSupport.cs:564` (`pointOfAttachment.DistanceToStructureAbove(HostElement.Document)`), `Kelly-Revit-Logic-v5/src/Updaters/ElementServices/SuspendedSupportElementService.cs:56` (`familyInstance.Document`)
- The timing probe: `Kelly-Revit-Logic-v5/src/Supports/SupportBuildTiming.cs:51` passes one `document` variable for every ray

**What happens.** The Revit API hands out a new managed `Document` wrapper from `Element.Document`; two wrappers of one open document are `Equals` but not the same reference. `AutoUpdater.KeyOf` (line 120) says so itself: "the hash code is the same for every wrapper of one open document". With `ReferenceEquals`, and with only a `WeakReference` keeping the cached wrapper alive, a call that passes `HostElement.Document` misses both caches: it collects every `View3D` in the document and constructs a new `ReferenceIntersector`, per rod. That is exactly the cost the two XML remarks say the caches removed. `SupportBuildTiming.TimeRaycasts` reuses one wrapper, so it measures the hit case and under-reports what Suspended Support Manager pays.

**Effect.** A probable part of the filed Suspended Support Manager slowness on large projects, and of every geometry change to a trapeze or pipe hanger (the support updater raycasts per element).

**Fix.** Compare with `cachedDocument.Equals(document)` and hold the cached document strongly but clear it when `!cachedDocument.IsValidObject`; or key both caches on `document.GetHashCode()` plus `document.CreationGUID`, as `AutoUpdater.KeyOf` does. Change `TimeRaycasts` to pass `element.Document` so it times the real path.

**To verify.** One in-Revit test: `Assert.That(ReferenceEquals(element.Document, element.Document), Is.False)`; then count `ReferenceIntersector` constructions across two `DistanceToStructureAbove` calls through `element.Document`.

**Effort** 1. **Risk** Low.

### F7 (Faster): opening a project scans the model at least eight times

**Where**

- `Kelly-Revit-Logic-v5/src/Caches/NumberedDocumentCache.cs:36-38`: `ElementFilterTools.InstancesHavingParameterContent(Document, definition)` then `GetViewIndependentElements(filter).Select(element => element.GetValue(definition, ValueIfNull.String))`
- `Kelly-Revit-Logic-v5/src/Elements/ElementFilterTools.cs:168-174`: the filter is an `ElementParameterFilter` (a slow filter that expands each element)
- Ribbon: `Kelly-Revit-v5/modules/Trade.All/Commands/Assigners/AssignerComboBoxPopulator.cs:35-51` creates six combo boxes; four of them build a numbered cache (`AssignerLineNumberComboBox.cs:24`, `AssignerDetailingPackageComboBox.cs:28`, `AssignerSpoolNumberComboBox.cs:24`, `AssignerModuleNumberComboBox.cs:24`)
- Pane: `Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerDockablePane.cs:119` calls `AssignerValueReader.Read`, which runs every context's `ReadValues` (`AssignerContexts.cs:26`, `:34`, `:42`, `:58`: the same four caches again) plus `AssignerValueReader.cs:39-40`
- `Kelly-Revit-Logic-v5/src/Caches/SystemDocumentCache.cs:60`: `new ServiceDocumentCache(Document).Cache` inside every system cache

**What happens.** On `DocumentOpened` the ribbon populator reads Line Number, Detailing Package, Spool Number and Module Number with one whole-document slow-filter pass each. On the first `ViewActivated` the pane reads the same four again, plus one pass per added context. The fabrication service list is built seven times (ribbon service, ribbon system, pane services, pane systems, pane service context, pane system context and the system cache inside it). The same happens each time the user switches between two open projects (`ActivateProject` returns true), and for projects that are not Kelly projects.

**Effect.** Seconds added to every open and every project switch on a large model, on top of the three `DocumentOpened` handlers ([KTR5-4478](https://linear.app/jhkelly-ktr/issue/KTR5-4478) covers only the 3D view part).

**Fix.** One reader, one pass: a `ProjectAssignerValues` type in Kelly-Revit-Logic that takes the list of definitions, runs a single collector with an OR of the "has content" rules (or no slow filter at all and reads the parameters of each view-independent instance once), and returns the distinct values per definition together with one `ServiceDocumentCache` and one `SystemDocumentCache` built from it. The ribbon populator and the pane both read from the instance kept for the active document, refreshed by "Refresh List" and by the pane's refresh. Skip documents that are not Kelly projects.

**To verify.** `StepTimingLogExtensions` around `FillComboBoxesForOpenedDocument` and `AssignerValueReader.Read` on the largest test project.

**Effort** 4. **Risk** Medium (two consumers; the refresh points must stay).

### F8 (Faster): `RibbonComboBox.AddItem` is quadratic

**Where**

- `Kelly-Revit-UI/src/Ribbon/RibbonComboBox.cs:26`: `var comboBoxMemberExists = ComboBoxMemberExists(comboBoxMemberData);`
- `Kelly-Revit-UI/src/Ribbon/RibbonComboBox.cs:163`: `return IndexOfMember(ComboBox.GetItems(), comboBoxMemberData) >= 0;`
- `Kelly-Revit-UI/src/Ribbon/RibbonComboBox.cs:168`: `var keys = members.Select(m => (m.Name, m.ItemText, m.GroupName)).ToList();`
- `Kelly-Revit-UI/src/Ribbon/ProjectRibbonComboBox.cs:50-57`: the per-item loop

**What happens.** For each item added, `ComboBox.GetItems()` returns a new list of member wrappers, three properties are read from each across the managed boundary, and a tuple list is built. Members are never removed (Revit has no remove), so the list grows with every project opened in the session. A project with 3,000 spool numbers costs about 4.5 million member reads on open, and more for each further project.

**Fix.** In `AddProjectItems`, read `ComboBox.GetItems()` once into a `HashSet<(string Name, string ItemText, string GroupName)>` and add only the items not in it, updating the set as items are added. Keep `AddItem` for single adds.

**Effort** 1. **Risk** Low.

### F9 (Better): the fabrication service name prompt repeats

**Where**

- `Kelly-Revit-Logic-v5/src/Caches/ServiceDocumentCache.cs:84`: `private string _lastUnreadableNamesText = string.Empty;` (an instance field)
- `Kelly-Revit-Logic-v5/src/Caches/ServiceDocumentCache.cs:8`: the constructor calls `GetData();`, and lines 45-52 show the prompt when the text differs from the field
- `Kelly-Revit-Logic-v5/Changelog.md` (2026-12-14, package 5.26.1214.1243): "shows it again only when the list changes"

**What happens.** Every caller constructs a new `ServiceDocumentCache`, so the field is always empty when `GetData` runs and the comparison never suppresses anything. A project with one service name outside the "Group:Name" schema shows the prompt once per cache instance: seven times on open (F7), again on every project switch, every "Refresh List" and every tool that builds the cache. The fix recorded for [KTRL5-257](https://linear.app/jhkelly-ktr/issue/KTRL5-257) reduced one prompt per service to one prompt per instance, not to one per list.

**Fix.** Remember the last text per document outside the instance (a static dictionary keyed like `AutoUpdater.KeyOf`, cleared when the document closes), or move the prompt out of the cache: return the unreadable names and let the one caller that owns the user interaction show them. The second is the better shape, since a cache constructor should not open a dialog.

**Effort** 1. **Risk** Low.

### F10 (Better): the missing shared parameter dialog on projects that are not Kelly projects

**Where**

- `Kelly-Revit-Logic-v5/src/Documents/DocumentOpenedEventHandler.cs:48-58`: `GetMissingSharedParameterNames` and `reportMissingSharedParameters(missingNames)` run before `if (!document.IsKellyProject()) { return; }`
- `Kelly-Domain/src/Parameters/ParameterDefinitionRules.cs:22`: every definition that is not deprecated, not retired and has categories is checked
- `Kelly-Revit-v5/src/EventHandlers/MissingSharedParametersDialog.cs:24-27`: one line per missing name

**What happens.** A project with none of the Kelly shared parameters (an architect's model opened to look at, a client model, a sample) is missing all of them, so the error dialog "This project is missing Shared Parameters that are required for Kelly Tools To Operate" lists every checked definition (`ExternalParameterDefinition.csv` holds 291) and asks the user to email the list. It is modal and blocks the open each time.

**Fix.** Decide the Kelly project test first. For a Kelly project keep the dialog as it is. For any other project show nothing, or at most one line in the application log. If the maintainer wants third party detailers warned when they open a project that lacks the parameters, show a single sentence without the list when none of the definitions is present.

**To verify.** Open a Revit sample project with the add-in loaded.

**Effort** 1. **Risk** Low. Note: this may be intended; if so, the cost is the size of the dialog, and the short form above still applies.

### F11 (Faster): the service updater's per-element lookups

**Where**

- `Kelly-Revit-Logic-v5/src/Updaters/ElementServices/ServiceElementWriter.cs:47`: `ServiceSignatureTools.FindServiceIgnoreCase(serviceDataCache, lookupSignature)`, which is `Kelly-Domain/src/Signatures/ServiceSignatureTools.cs:37`: `services.FirstOrDefault(s => s.IsSignatureEqual(signature))`
- `Kelly-Revit-Logic-v5/src/Updaters/ElementServices/ServiceElementWriter.cs:56`: `MaterialTools.FindServiceMaterial(serviceData.GetSignature(), document)`, which is `Kelly-Revit-Logic-v5/src/Materials/MaterialTools.cs:26`: `document.GetElementByName<Material>(materialName)` (`DocumentExtensions.cs:997-999`: a collector over every material, compared by name)

**What happens.** For each element the writer searches the 723 services linearly and then collects every material in the document to find "Service - {signature}". A paste or a manual update of thousands of parts on a handful of services repeats the same two lookups thousands of times.

**Fix.** Inside `WriteServiceValuesAndMaterial`, keep a `Dictionary<string, (ServiceData Service, ElementId MaterialId)>` keyed by the lookup signature (ordinal, ignoring case) for the batch, so each distinct signature is resolved once.

**Effort** 1. **Risk** Low.

### F12 (Stronger): the pane's updater is application-wide and triggered by every added element

**Where**

- `Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerAddedContextUpdater.cs:89`: `UpdaterRegistry.RegisterUpdater(updater, true);` (no document: every document, family documents included)
- `:90`: `UpdaterRegistry.AddTrigger(id, new ElementIsElementTypeFilter(true), Element.GetChangeTypeElementAddition());`
- `:127`: `if (element.LookupParameter(value.Key).WriteText(value.Value))`
- `:33`: `AddInServices.GetService<AutoUpdaterService>()` on every execution

**What happens.** The trigger passes every element that is not a type: dimensions, tags, detail lines, sketch elements, views, elements of a family being edited. Revit therefore calls `Execute` for nearly every transaction that adds anything, in every open document, for the whole session. When no Auto-Assign is on it returns after a service lookup and a delegate call, which is small per call but constant. When one is on, it writes the pane's values (which belong to the pane's active project) to new elements of whichever document changed, found by parameter name with `LookupParameter`, which returns the first parameter of that name, not necessarily the Kelly shared parameter. The filed pane issues cover the active-project side; the registration breadth is not among them.

**Fix.** Register the updater per Kelly project in the same place the fifteen updaters are bound (`RegisterUpdater(updater, document, true)`), and release it with them. Build the trigger from the added contexts' definitions (`ElementFilterTools.Instances(definitionNames)`), rebuilt when the added contexts change, so only elements that can carry a context wake it. Write through `element.GetParameter(definition.DefinitionGuid)` as the other services do. In `Execute`, return when `data.GetDocument()` is not the pane's project.

**Effort** 2. **Risk** Medium.

### F13 (Stronger): a personal row order stored in a shared element of a workshared model

**Where**

- `Kelly-Revit-Logic-v5/src/Documents/ProjectStringList.cs:112-118`: `var storage = FindStorage(document) ?? DataStorage.Create(document); ... storage.SetEntity(entity);`
- `Kelly-Revit-v5/modules/Trade.All/DockablePanes/Assigner/AssignerDockablePane.cs:57`: `ViewModel.RowOrderChanged += (_, _) => SaveToActiveProject(ViewModel.RowOrder, AssignerRowOrderStore.Write);`

**What happens (to verify).** The order of the pane's rows is written to one `DataStorage` element per project, in its own transaction, whenever a user drags a row. In a workshared model that element is borrowed by the first user who reorders; until that user synchronizes, any other user's drag starts a transaction that Revit ends with a "can't edit the element until ... resaves" failure. Each reorder also adds an undo step and marks the model changed. The added contexts share the mechanism but are project data, where a shared element is the right place.

**Fix.** Keep the row order per user, outside the model (the settings store, keyed by project), and leave only the added contexts in extensible storage. If the order must travel with the project, check `WorksharingUtils.GetCheckoutStatus` first and skip the write silently when another user owns the element.

**To verify.** Two local files of one central model: reorder rows in the first, then in the second, without synchronizing.

**Effort** 2. **Risk** Medium (existing saved orders need a one-time read from the project).

### F14 (Stronger): Serilog's static logger is shared with every add-in in the process

**Where**

- `Kelly-Revit-v5/src/App.cs:19`: `Log.Logger = Logger;` and `:44`: `Log.CloseAndFlush();`
- Layer code that writes through the static: `Kelly-Windows-v3/src/Common/ExceptionExtensions.cs` (`Log.Error(exception, "{Subject:l}", subject);`), `Kelly-Revit-Logic-v5/src/Caches/DataFileLoader.cs:64-79`, `Kelly-Revit-UI/src/Commands/CommandRunner.cs`, `Kelly-Windows-v3/src/Hosting/ServiceProvider.cs:84`

**What happens.** In Revit 2024 (.NET Framework, one application domain) every add-in that loads the same Serilog assembly shares `Serilog.Log.Logger`. Whichever add-in assigns it last owns it: if another add-in assigns after Kelly's `App` constructor, every `ReportToUser`, data load and command failure of the Kelly layers is written to that add-in's log (or nowhere) and the Kelly application log stays empty; the other way round, other add-ins' lines land in the Kelly log, and `Log.CloseAndFlush()` at Kelly's shutdown closes a logger others may still use. The in-Revit test notes already record a Serilog clash.

**Fix.** Keep the logger in a Kelly-owned static (`KellyLog.Logger` in Kelly-Windows, set by the host) and have the layers log through it; leave `Serilog.Log.Logger` alone. Dispose the Kelly logger at shutdown instead of `Log.CloseAndFlush()`.

**To verify.** With another Serilog-using add-in installed, compare `C:\Projects\Revit\Application` after a forced `ReportToUser`.

**Effort** 2. **Risk** Medium (touches four layers; mechanical).

### F15 (Stronger): the licence token in an error dialog

**Where.** `Kelly-Revit-v5/src/App.cs:113`: `sb.AppendLine($"JWT: {licenseEvidence.JWT}");` and `:33`: `"... Include a screenshot of this message."`

**What happens.** When the Telerik licence does not register, the dialog prints the licence token and asks the user, who may be a third party detailer, to send a screenshot of it. The token is the company's Telerik licence evidence.

**Fix.** Show only `IsValid`, `Type` and the help line; write the token's first and last few characters to the application log for support.

**Effort** 1. **Risk** Low.

### F16 (Stronger): a failed startup leaves the services running

**Where.** `Kelly-Revit-v5/src/App.cs:88-121`: after `ServiceProvider.StartAndRegisterAll(applicationServices)` succeeds, the Telerik reference check (`:103`) and the licence check (`:120`) each `return Result.Failed;` without `ServiceProvider.Stop()`.

**What happens.** Revit does not call `OnShutdown` for an add-in whose `OnStartup` failed. `EventService` stays subscribed to 23 events and the ribbon tabs built by `RibbonService` stay, so document opens still register updaters and reset views in an add-in Revit reported as failed. `ServiceProvider.StartAndRegisterAll` already stops what it started when a service fails ([KW3-95](https://linear.app/jhkelly-ktr/issue/KW3-95) covers that path); these two later exits do not.

**Fix.** Run the Telerik reference and licence checks before the services start (neither needs them), or call `ServiceProvider.Stop()` before each `return Result.Failed;`.

**Effort** 1. **Risk** Low.

### F17 (Faster): the startup data load

**Where**

- `Kelly-Windows-Data-v3/src/Services/DataDirectory.cs:160` and `:167`: `var sha256 = ComputeSha256(file.FileName);` then `var rows = ReadAll<T>(file.FileName);` (two full reads of each file)
- `Kelly-Domain/src/Data/DataStore.cs:206-230`: 22 `Read<T>()` calls in sequence on the calling thread
- `Kelly-Revit-Logic-v5/src/Caches/DataFileService.cs:74`: `new ProductCache(store)` and the other caches build a second object per row

**What happens.** About 46 MB of CSV is read twice at every Revit start (hash pass, then parse pass), file after file, on the user interface thread. `Product.csv` (16 MB, 181,440 rows) and the custom data file (11 MB, 166,058 rows) dominate; both stay in memory as records, and products a second time as `Product` models. Lazy loading of the custom data files is filed ([KD-83](https://linear.app/jhkelly-ktr/issue/KD-83)); the double read and the serial load are not. Reading twice also leaves a gap between the bytes hashed and the bytes parsed.

**Fix.** In `ReadAllVerified`, read the file once into a buffer (or wrap the stream in a `CryptoStream` in read mode), parse from it, and compare the hash after the parse; `IDataFileReader` gains a `Read<T>(Stream stream, string path)` overload. Load the record types with `Parallel.Invoke` or tasks (no Revit API is involved; report progress from the calling thread after each completes). Add a `StepTimingLogExtensions` line per `OnStartup` step to the application log, since no startup timing exists today.

**To verify.** The timing line, before and after.

**Effort** 2. **Risk** Low.

### F18 (Faster): every definition lookup walks the service registry

**Where**

- `Kelly-Revit-v5/src/App.cs:162` and `:243-245`: the resolver registered with `DefinitionRegistry` calls `ServiceProvider.GetService<DataFileService>()` for every name
- `Kelly-Windows-v3/src/Hosting/ServiceProvider.cs:19`: `var exact = Services.FirstOrDefault(service => service.GetType() == typeof(T));` over a `HashSet<IApplicationService>`
- Hot callers: `Kelly-Revit-Logic-v5/src/Parameters/ParameterValueExtensions.cs` (`DefinitionRegistry.Resolve(...)` in each of `GetJhkComponentId`, `GetJhkProductCode`, `GetJhkProductRange`, ...), and each `DataFiles.Components`/`Services`/`Systems` read (`App.Caches`)

**What happens.** Each parameter read by name allocates a closure and an enumerator and compares types across the registered services before it reaches the dictionary. It is small per call and sits under every per-element loop in the updaters and the managers.

**Fix.** Have the host capture the `DataFileService` instance once (it constructs it at `App.cs:79`) and close over it in the resolver and in `App.Caches`; in `ServiceProvider`, keep a `Dictionary<Type, IApplicationService>` for the exact-type case.

**Effort** 1. **Risk** Low.

---

## Remarks on filed issues

- [KTR5-5036](https://linear.app/jhkelly-ktr/issue/KTR5-5036) (events appended to the development log): make sure its scope names `DocumentChanged` (`Kelly-Revit-v5/src/Services/EventService.cs:29`). It fires for every committed transaction, so a tool that commits per element (`TrapezeVerticalMemberTools.cs:142-165`: two transactions per trapeze) pays a `Directory.Exists` and a `File.AppendAllText` per commit (`Kelly-Windows-v3/src/Text/StringExtensions.cs:43-57`). It matters more than the selection and view events the title names.
- [KTRL5-152](https://linear.app/jhkelly-ktr/issue/KTRL5-152) (trapeze reset "Succeeded" when the group cannot start): at `Kelly-Revit-Logic-v5/src/Supports/TrapezeVerticalMemberTools.cs:169-171` and `:300-302` the `else` branch calls `operationService.RollBack()` on an operation that never started, and `OperationService.RollBack` throws `InvalidOperationException` when `!IsStarted` (`OperationService.cs:230-233`). The outcome there is an exception, not a silent success; the `OperationService.Run` migration removes both.
- [KTRL5-252](https://linear.app/jhkelly-ktr/issue/KTRL5-252): widen it to the updater bindings and the pane state (F1), or link F1 to it; the three share one fix (act in `DocumentClosed`).
- Suspended Support Manager slow on large projects: F6 should be checked before more timing work, because the timing probe cannot see it.
- [KD-83](https://linear.app/jhkelly-ktr/issue/KD-83) and [KTR5-5026](https://linear.app/jhkelly-ktr/issue/KTR5-5026): the data folder holds both `CustomDataUpdater.csv` and `FabricationPartCustomData.csv` at 166,058 rows and about 11 MB each (the two files differ in content); only one record type is read at startup. Worth deciding which one ships when [KTR5-5065](https://linear.app/jhkelly-ktr/issue/KTR5-5065) trims the installers.

## Larger redesign options

1. **A per-document session object.** One `KellyDocumentSession`, created when a Kelly project is opened or created and disposed when `DocumentClosed` succeeds, owns everything now keyed on a document in separate statics: the updater bindings, the Assigner value lists, the service and system lists, the raycast view and intersector, the "last prompt shown" state. It removes F1, F2, F6, F7 and F9 as a class of fault instead of one by one, and gives [KTR5-3142](https://linear.app/jhkelly-ktr/issue/KTR5-3142) a single place to log state. Cost: about 8 to 16 points across Kelly-Revit-Logic, Kelly-Revit-UI and the add-in; the document identity rule (`Equals`, not reference) has to be right once. Risk Medium.
2. **The data store as the one indexed read model.** `DataStore` already indexes ten record sets; move the remaining lookups into it (component by id, product by product code, service and system by signature), drop the parallel `Models` lists and the `DataFiles` delegates and `App.Caches` hops, and load tool-only files on first use. It removes F5, F11, F17 and F18 and roughly halves the memory held for products. Cost: about 8 points, mostly in Kelly-Domain with a repin up the stack. Risk Medium (the `Component` and `Product` wrapper types are used widely; keep them as thin views over the records).
3. **One updater with a shared batch context.** Replace the fifteen `AutoUpdater` registrations and the pane's updater with one `IUpdater` whose trigger is the union of the services' filters and which runs the element services in order over one batch, sharing the fabrication configuration, component lookups and material cache for the batch. It cuts Revit's per-transaction trigger evaluation and the repeated element expansion (`ExpandViewIndependentElements` runs once instead of up to fifteen times), and makes the per-updater on and off state a Kelly setting rather than Revit's application-wide flag, which several filed issues trip over. Trade-offs: the per-updater switches and the Revit updater reports must be rebuilt on the Kelly side, each service needs its own filter test inside the batch, and it should follow the updater configuration reviews already filed. Cost: 16 points or more, split first. Risk High.
