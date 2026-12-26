CREATE OR REPLACE FUNCTION public.sync_staff_auth_profile_status()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO ''
AS $function$
BEGIN
  UPDATE public.staff_auth_profiles
  SET
    role = NEW.role,
    active = (NEW.active IS TRUE AND NEW.deleted_at IS NULL),
    updated_at = now()
  WHERE staff_id = NEW.id::text;

  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION public.sync_staff_auth_profile_status() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS sync_staff_auth_profile_status ON public.staff;
CREATE TRIGGER sync_staff_auth_profile_status
  AFTER UPDATE OF role, active, deleted_at ON public.staff
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_staff_auth_profile_status();
