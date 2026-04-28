# example-supervisor-service

Sample [vSphere Supervisor Service](https://techdocs.broadcom.com/us/en/vmware-cis/vsphere/vsphere-supervisor/8-0/vsphere-supervisor-services-and-workloads-8-0/managing-supervisor-services-with-vsphere-iaas-control-plane/add-a-vsphere-services-to-vcenter-server.html) in **Carvel** format so it appears under **vSphere Client → Workload Management → Services** after you register the YAML with vCenter. The product name shown in the UI comes from the Carvel `PackageMetadata` `displayName`: **Tanzu Platform**.

## What is in the repo

| Path | Purpose |
| --- | --- |
| `bundle/config/sample.yaml` | “Shell” workload: `Namespace` + `ConfigMap` only (no app image) so you can validate registration and install with minimal moving parts. |
| `carvel/supervisor-service-v0.1.0.yaml` | `Package` + `PackageMetadata` to drag into vCenter or pass to `govc namespace.service.create -spec-type=carvel`. |
| `scripts/publish-bundle.ps1` / `publish-bundle.sh` | Pushes `bundle/` to your registry with `imgpkg` (you must set the `image:` in the Package to that bundle). |

vCenter stores Supervisor Services in **Carvel** form by default (`Package` and `PackageMetadata`); the controller resolves the **imgpkg** bundle in your registry and applies it with **kapp** (ytt paths point at `config` inside the bundle). This matches the API shape in [govmomi `supervisorsvc.go`](https://github.com/vmware/govmomi/blob/main/vapi/namespace/supervisorsvc.go) (`carvel_spec` / `SupervisorServicesCarvelSpec`).

## Prerequisites

- vSphere 8+ with **Workload Management / Supervisor** and privileges to **Manage Supervisor Services**.
- A container registry your **Supervisor and vCenter can pull from** (Harbor, Docker Hub private repo, and so on), with `imgpkg` + Docker credential helpers or `docker login`.
- [Carvel **imgpkg**](https://carvel.dev/imgpkg/) (and, for the CLI path, a recent [govc](https://github.com/vmware/govmomi) that supports `namespace.service.create` with `-spec-type=carvel`).

## 1) Publish the bundle

Replace the registry path with your own, then from the repo root (PowerShell):

```powershell
.\scripts\publish-bundle.ps1 -BundleImage 'my.registry.example.com/myproject/tanzu-platform-sample:0.1.0'
```

or Bash:

```bash
chmod +x ./scripts/publish-bundle.sh
./scripts/publish-bundle.sh my.registry.example.com/myproject/tanzu-platform-sample:0.1.0
```

Copy the **bundle reference** (prefer the digest that `imgpkg` prints) into `carvel/supervisor-service-v0.1.0.yaml` under `spec.template.spec.fetch[0].imgpkgBundle.image`.

## 2) Register the service on vCenter

**UI:** **Workload Management** → **Services** → select your vCenter instance → drag **`carvel/supervisor-service-v0.1.0.yaml`** onto **Add New Service** → follow the wizard (accept EULA if prompted) → **Finish**.

**CLI (optional):**

```text
govc namespace.service.create -spec-type=carvel carvel/supervisor-service-v0.1.0.yaml
```

## 3) Install the version on a Supervisor

In **vSphere Client**: **Supervisor Management** (or the Supervisors / Services view for your environment) → **Services** → your service → **Install** (or **Manage service**) and choose version **0.1.0**, target Supervisor, and any optional YAML service config. Exact menu labels vary by vCenter release; see your documentation for *Install a Supervisor Service on a Supervisor*.

## Notes

- The **Tanzu Platform** string is a **display name** only; this repo is a minimal placeholder, not a VMware product entitlement.
- If pulls fail, confirm registry **trust/CA** on the Supervisors and that firewall/DNS can reach the registry — same as any private OCI for Supervisor Services.
- For additional versions, duplicate the `Package` / metadata pattern and use `govc namespace.service.version.create` with a new manifest, or the vCenter UI, depending on your workflow.
