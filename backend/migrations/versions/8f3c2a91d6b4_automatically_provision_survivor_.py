"""Automatically provision SAFE-LINK survivor profiles."""

from alembic import op


revision = "8f3c2a91d6b4"
down_revision = "611c4ac05871"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("""
        CREATE OR REPLACE FUNCTION public.handle_new_safe_link_user()
        RETURNS trigger
        LANGUAGE plpgsql
        SECURITY DEFINER
        SET search_path = ''
        AS $$
        DECLARE
            profile_name text;
        BEGIN
            profile_name := COALESCE(
                NULLIF(
                    LEFT(
                        BTRIM(NEW.raw_user_meta_data ->> 'display_name'),
                        150
                    ),
                    ''
                ),
                NULLIF(SPLIT_PART(COALESCE(NEW.email, ''), '@', 1), ''),
                'SAFE-LINK User'
            );

            INSERT INTO public.user_profiles (
                id,
                display_name,
                role,
                is_active
            )
            VALUES (
                NEW.id,
                profile_name,
                'survivor',
                TRUE
            )
            ON CONFLICT (id) DO NOTHING;

            RETURN NEW;
        END;
        $$;
    """)

    op.execute("""
        CREATE TRIGGER on_auth_user_created_safe_link
        AFTER INSERT ON auth.users
        FOR EACH ROW
        EXECUTE FUNCTION public.handle_new_safe_link_user();
    """)

    op.execute("""
        REVOKE ALL ON FUNCTION
        public.handle_new_safe_link_user() FROM PUBLIC;
    """)


def downgrade() -> None:
    op.execute("""
        DROP TRIGGER IF EXISTS
        on_auth_user_created_safe_link ON auth.users;
    """)

    op.execute("""
        DROP FUNCTION IF EXISTS
        public.handle_new_safe_link_user();
    """)
