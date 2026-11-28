defmodule PublicSituationMachineTurnZero.Repo.Migrations.RetainStorybookingStagingRevisions do
  use Ecto.Migration

  def up do
    execute "ALTER TABLE storybooking_staging_records DROP CONSTRAINT storybooking_staging_records_pkey, ADD PRIMARY KEY (id, revision)"
  end

  def down do
    execute "ALTER TABLE storybooking_staging_records DROP CONSTRAINT storybooking_staging_records_pkey, ADD PRIMARY KEY (id)"
  end
end
