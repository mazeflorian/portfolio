import streamlit as st
import pandas as pd
import numpy as np


st.title('My Analyst')


# Initialize connection.
conn = st.connection('mysql', type='sql')

# Perform query.
df = conn.query('SELECT id, balance from accounts;', ttl=600)

# Afficher toutes les lignes au départ
st.dataframe(df)

st.write('which account\'s balance do you wish to change?')
user_input = st.text_input('Enter an account id')

def button_handler():
    if user_input:
        # Comparaison en texte (convertit la colonne id en string pour la comparaison)
        result = df[df['id'].astype(str) == user_input.strip()]

        if not result.empty:
            st.dataframe(result)
        else:
            st.warning(f"Aucun compte trouvé avec l'id {user_input}")
    else:
        st.warning("Veuillez entrer un id")

st.button('validate', on_click=button_handler)