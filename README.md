# Setup

To setup byos, you need to do the following

- Create a new google cloud project. You can re-use an existing project but it is advised to create a new project just for byos.
- Create a service account to run terraform. The private key of this account stays with the customer and does not come to the fireflies team. This is exclusively for running the terraform commands
- Clone the repository
- Set all the necessary variables in terraform.tfvars file
- Run terraform apply
- Verify the changes
- Enter yes
- Wait for the configuration to apply to your project

Make sure you save the terraform.tfstate someplace safe after the apply command is successful. 

Note: The terraform configuration creates a new gcp bucket for this purpose. However, if you want to re-use an existing bucket, you can do so by either importing the bucket into terraform. 


# Variables to set

At the time of writing, customers are required to set the following variables in the terraform.tfvars file

- project_id
- bucket_name 
- credentials_file 

Please do not change the `service_account_email` variable unless fireflies team has advised you to do so. 

# File Structure

- `bucket.tf` : The bucket configuration. This is intentionally left vague to let customers decide their settings  
- `main.tf` : The entrypoint for google cloud configuration. However, the configuration is controlled by variables  
- `permissions.tf` : The file that defines permissions need for the operation  
- `search.tf` : The permissions that let Fireflies search index your meetings inside your bucket (see below)  
- `terraform.tfvars` : All the variables required for the configuration to work. Customers are encouraged to change the necessary environment variables in this file to their project specific ones  


# Permissions Requested

Fireflies requires the following permissions on google cloud storage to successfully run. 

```
storage.objects.create
storage.objects.delete
storage.objects.get
storage.objects.list
storage.objects.update
storage.objects.getIamPolicy

storage.buckets.list
storage.buckets.get
storage.buckets.getIamPolicy
```

These permissions are not wildcard permissions and are bound to the bucket specified by the customer.  This is defined in the condition section of the permissions.tf file


# Search index in your bucket

Fireflies keeps the search index for your workspace in your bucket, under the `tpuf/` prefix. The index is stored by Turbopuffer, our search provider, whose service account `tpuf-fireflies-us-central1@turbopuffer.iam.gserviceaccount.com` reads and writes it. Set `enable_search = true` in `terraform.tfvars` to turn it on; it is off by default. Then `search.tf` creates the managed folder `tpuf/` in your bucket and grants that service account `roles/storage.objectUser` on that folder only. It can list, read, write and delete objects under `tpuf/` and has no access to anything else in your bucket. Setting `enable_search` back to `false` removes the grant and the managed folder, but the index objects stay in your bucket under `tpuf/`. To delete them, run `gcloud storage rm -r gs://<your-bucket>/tpuf/`.

Managed folders need uniform bucket-level access, so `bucket.tf` turns it on. Uniform bucket-level access turns off per-object ACLs in the bucket: access is then decided only by IAM. If you rely on object ACLs in this bucket, talk to the Fireflies team before applying.

The index is stored in your bucket, but Turbopuffer serves it from GCP `us-central1`. A bucket in `us-central1` keeps those reads in one region. In any other location, Turbopuffer's reads may incur Cloud Storage data transfer charges; see [Cloud Storage pricing](https://cloud.google.com/storage/pricing) for your bucket's location.

If your organization enforces domain restricted sharing (`iam.allowedPolicyMemberDomains`), granting a service account from outside your organization fails. Talk to the Fireflies team before applying `search.tf`.

Fireflies checks every 12 hours whether the grant is in place and then moves your search index into your bucket on its own; you don't need to tell us. To see the grant, the Fireflies service account reads the permissions of the `tpuf/` managed folder, so `permissions.tf` gives it `storage.managedFolders.get` and `storage.managedFolders.getIamPolicy` (read-only: it cannot change the folder, its permissions or its objects).

# Changes

- **2026-12-24:** `permissions.tf` adds `storage.managedFolders.get` and `storage.managedFolders.getIamPolicy` to the Fireflies AI BYOS Bucket Role, so Fireflies can see the `tpuf/` grant. **If you applied this Terraform before, pull the latest version and run `terraform apply` again.** Without it, Fireflies can't tell that search access is set up and won't move your index.
